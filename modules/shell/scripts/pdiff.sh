#!/usr/bin/env bash
set -euo pipefail

# root dataset that gets rolled back to @blank on boot
readonly dataset="zroot/root"
readonly cyan=$'\e[36m'
readonly red=$'\e[1;31m'
readonly green=$'\e[1;32m'
readonly yellow=$'\e[1;33m'
readonly white=$'\e[37m'
readonly dimWhite=$'\e[2;37m'
readonly boldWhite=$'\e[1;37m'
readonly boldBlue=$'\e[1;34m'
readonly dim=$'\e[2m'
readonly bold=$'\e[1m'
readonly reset=$'\e[0m'

# globals, filled once in main
files=
owned=
declare -A unp=()
declare -A newDirs=()
declare -A mountSet=()
declare -a mounts=()
readonly -a excludedRoots=(/tmp /nix /dev /proc /run /sys /persistent)

isExcludedPath() {
	local root
	for root in "${excludedRoots[@]}"; do
		[[ $1 == "$root" || $1 == "$root/"* ]] && return 0
	done
	return 1
}

# created since @blank, tab-separated: kind, path
# kinds: d new dir, f unpersisted file, l symlink owned by nix or preservation
# -F file type, -H tab-separated, -h no \0ooo escaping
# zfs columns: change, type, path
listNew() {
	local diff
	local links ownedPaths

	diff=$(zfs diff -FHh "$dataset@blank" "$dataset" |
		awk -F'\t' '$1 == "+" { print $2 "\t" $3 }')
	links=$(awk -F'\t' '$1 == "@" { print $2 }' <<<"$diff")

	# one readlink for all symlinks, forking per link is what made this slow
	ownedPaths=
	if [[ -n $links ]]; then
		ownedPaths=$(
			paste <(printf '%s\n' "$links") <(xargs -d '\n' readlink -m -- <<<"$links") |
				awk -F'\t' '$2 ~ "^/(nix/store|persistent)/" { print $1 }'
		)
	fi

	awk -F'\t' '
    FILENAME == ARGV[1] { skip[$0]; next }
    $2 in skip { print "l\t" $2; next }
    $1 == "/"  { print "d\t" $2; next }
    { print "f\t" $2 }
  ' <(printf '%s\n' "$ownedPaths") <(printf '%s\n' "$diff")
}

# count changed files/links under each directory below $1 (stdin: paths)
countTree() {
	local root=${1%/}
	[[ -n $root ]] || root=/
	awk -v root="$root" '
    {
      path = $0
      if (root == "/") {
        if (substr(path, 1, 1) != "/") next
        rel = substr(path, 2)
        parent = "/"
      } else {
        if (substr(path, 1, length(root)) != root || substr(path, length(root) + 1, 1) != "/") next
        rel = substr(path, length(root) + 2)
        parent = root
      }
      if (rel == "") next
      parts = split(rel, names, "/")
      for (i = 1; i < parts; i++) {
        parent = parent == "/" ? parent names[i] : parent "/" names[i]
        count[parent]++
      }
    }
    END { for (path in count) print path "\t" count[path] }
  '
}

countChangedFiles() {
	local root=${1%/}
	[[ -n $root ]] || root=/
	awk -v root="$root" '
    BEGIN {
      excluded[1] = "/tmp"; excluded[2] = "/nix"; excluded[3] = "/dev"
      excluded[4] = "/proc"; excluded[5] = "/run"; excluded[6] = "/sys"
      excluded[7] = "/persistent"
    }
    $0 == "" { next }
    root == "/" {
      for (i = 1; i <= 7; i++) {
        if ($0 == excluded[i] || index($0, excluded[i] "/") == 1) next
      }
    }
    root == "/" {
      if (substr($0, 1, 1) == "/") count++
      next
    }
    substr($0, 1, length(root)) == root && substr($0, length(root) + 1, 1) == "/" { count++ }
    END { print count + 0 }
  ' <<<"$files"
}

# does $1 have a mount below it
hasMount() {
	local m
	for m in "${mounts[@]}"; do
		[[ $m == "$1"/* ]] && return 0
	done
	return 1
}

# list the current directory, or recursively search it when a query is present
# line format: path, state rank, group, name, count, state, icon, colored name, detail
entries() {
	local cur=$1 query=${2:-} base fullPath type path countKey n o group color info parent state count current pseudo
	local -A cnt=() own=()
	local -a fdArgs=()

	while IFS=$'\t' read -r base n; do
		cnt[$base]=$n
	done < <(countTree "$cur" <<<"$files")

	while IFS=$'\t' read -r base n; do
		own[$base]=$n
	done < <(countTree "$cur" <<<"$owned")

	parent=${cur%/}
	parent=${parent%/*}/
	[[ $cur == / ]] || printf '%s\t-1\t0\t../\t%s\t%s%s%s\t%s%s%s\t\n' \
		"$parent" "" "$boldBlue" '' "$reset" "$boldBlue" ../ "$reset"

	current=${cur%/}
	if [[ -n $query ]]; then
		isExcludedPath "$current" && return 0
		fdArgs=(--unrestricted --print0 --absolute-path --full-path --fixed-strings --ignore-case)
		if [[ -z $current ]]; then
			for pseudo in "${excludedRoots[@]}"; do fdArgs+=(--exclude "$pseudo/**"); done
		fi
		fdArgs+=("$query" "$cur")
	else
		fdArgs=(--unrestricted --print0 --absolute-path --max-depth 1 . "$cur")
	fi
	{ fd "${fdArgs[@]}" || [[ $? -eq 1 ]]; } |
		while IFS= read -r -d '' fullPath; do
			fullPath=${fullPath%/}
			if [[ -z $current ]] && isExcludedPath "$fullPath"; then continue; fi
			base=${fullPath#"$cur"}
			path=$fullPath
			color= info= state= count=
			if [[ -L $fullPath ]]; then
				type=l
			elif [[ -d $fullPath ]]; then
				type=d
			else
				type=f
			fi

			case $type in
			l)
				group=1 color=$cyan state=LINK
				;;
			d)
				group=0
				countKey=$path
				n=${cnt[$countKey]:-0}
				o=${own[$countKey]:-0}
				if [[ -n ${mountSet[$countKey]:-} ]]; then
					color=$green state=MOUNT
				elif [[ -n ${newDirs[$countKey]:-} ]]; then
					if ((n > 0)); then
						count=$n
						if ((o > 0)) || hasMount "$countKey"; then
							color=$yellow state=MIXED
						else
							color=$red state=UNPERSISTED
						fi
					elif ((o > 0)) || hasMount "$countKey"; then
						color=$green state=PERSISTED
					else
						color=$red state=UNPERSISTED
					fi
				elif ((n == 0)); then
					color=$green state=PERSISTED
				else
					count=$n
					color=$yellow state=CHANGED
				fi
				;;
			*)
				group=1
				if [[ -n ${unp[$path]:-} ]]; then
					color=$red state=UNPERSISTED
				else
					state=PERSISTED
				fi
				;;
			esac
			if [[ $type == d ]]; then path+=/; fi

			local icon rank stateSymbol
			case $type in
			d) icon='' ;;
			l) icon='' ;;
			*) icon='' ;;
			esac
			case $state in
			UNPERSISTED)
				rank=0 stateSymbol='!'
				if [[ $type == d ]]; then color=$red; else color=$dimWhite; fi
				;;
			CHANGED | MIXED) rank=1 stateSymbol='~' color=$yellow ;;
			PERSISTED | MOUNT)
				rank=2 stateSymbol='+'
				if [[ $type == d ]]; then color=$green; else color=$white; fi
				;;
			LINK) rank=3 stateSymbol='@' color=$cyan ;;
			esac
			[[ $type != d ]] || base+=/
			printf '%s\t%s\t%s\t%s\t%s%s%s\t%s%s%s\t%s%s%s\t%s%s%s\n' \
				"$path" "$rank" "$group" "$base" "$color" "$stateSymbol" "$reset" \
				"$color" "$icon" "$reset" "$color" "$base" "$reset" "$dim" "$info" "$reset"
		done
}

browse() {
	local cur=/ pick header footer previewWindow tempDir entriesFile alphaFile stateFile searchRaw searchList filesFile ownedFile newDirsFile mountsFile cleanup reloadSearch sortMode query result key selected activeList modeLabel nextMode changedFiles p
	local -a resultLines=()
	tempDir=$(mktemp -d /tmp/pdiff.XXXXXX)
	entriesFile=$tempDir/entries
	alphaFile=$tempDir/alphabetical
	stateFile=$tempDir/state
	searchRaw=$tempDir/search-raw
	searchList=$tempDir/search
	filesFile=$tempDir/files
	ownedFile=$tempDir/owned
	newDirsFile=$tempDir/new-dirs
	mountsFile=$tempDir/mounts
	printf -v cleanup 'rm -rf -- %q' "$tempDir"
	trap "$cleanup" EXIT
	printf '%s\n' "$files" >"$filesFile"
	printf '%s\n' "$owned" >"$ownedFile"
	: >"$newDirsFile"
	for p in "${!newDirs[@]}"; do printf '%s\n' "$p" >>"$newDirsFile"; done
	printf '%s\n' "${mounts[@]}" >"$mountsFile"
	export PDIFF_FILES_FILE=$filesFile PDIFF_OWNED_FILE=$ownedFile
	export PDIFF_NEW_DIRS_FILE=$newDirsFile PDIFF_MOUNTS_FILE=$mountsFile

	# fzf runs the preview through $SHELL, force bash in case the login shell is fish
	export SHELL=$BASH

	local preview='
	    if [ -d {1} ]; then ls -A --color=always -- {1}
    elif [ ! -s {1} ]; then echo "(empty file)"
    elif grep -Iq . {1}; then head -n 60 -- {1}
    else file -- {1}
    fi'
	local previewWindow='
    if [[ ${FZF_COLS:-$COLUMNS} -lt 130 ]]; then
      echo "change-preview-window(wrap,up)"
    else
      echo "change-preview-window(wrap)"
    fi
  '

	while true; do
		changedFiles=$(countChangedFiles "$cur")
		entries "$cur" >"$entriesFile"
		LC_ALL=C sort -t $'\t' -k3n -k4f "$entriesFile" >"$alphaFile"
		LC_ALL=C sort -t $'\t' -k2n -k3n -k4f "$entriesFile" >"$stateFile"
		sortMode=alpha
		query=
		while true; do
			if [[ $sortMode == alpha ]]; then
				activeList=$alphaFile
				modeLabel='name'
				nextMode='state'
			else
				activeList=$stateFile
				modeLabel='state'
				nextMode='name'
			fi
			if [[ -n $query ]]; then
				entries "$cur" "$query" >"$searchRaw" || true
				if [[ $sortMode == alpha ]]; then
					LC_ALL=C sort -t $'\t' -k3n -k4f "$searchRaw" >"$searchList"
				else
					LC_ALL=C sort -t $'\t' -k2n -k3n -k4f "$searchRaw" >"$searchList"
				fi
				activeList=$searchList
			fi
			header="${bold}path:${reset} ${cur}"$'\n'"${bold}changed files:${reset} ${changedFiles}"$'\n'"${bold}sort:${reset} ${modeLabel}"
			footer="${dim}ctrl-s - switch to ${nextMode} sorting${reset}"
			printf -v reloadSearch '%q __search %q {q} %q' "$0" "$cur" "$sortMode"
			result=$(fzf --ansi --no-sort --layout=reverse --scheme=path \
				--delimiter='\t' --with-nth=5.. --tabstop=2 \
				--header="$header" --header-first --header-border --header-label='pdiff' \
				--footer="$footer" --footer-border --footer-label='binds' \
				--preview="$preview" --preview-window='right:50%:wrap' \
				--bind="resize,start:transform:$previewWindow" \
				--bind="change:reload($reloadSearch)" \
				--print-query --expect=ctrl-s --query="$query" <"$activeList") || return 0
			mapfile -t resultLines <<<"$result"
			query=${resultLines[0]:-}
			key=${resultLines[1]:-}
			selected=${resultLines[2]:-}
			if [[ $key == ctrl-s ]]; then
				[[ $sortMode == alpha ]] && sortMode=state || sortMode=alpha
				continue
			fi
			[[ -n $selected ]] || return 0
			pick=${selected%%$'\t'*}
			break
		done

		if [[ $pick == */ ]]; then
			cur=$pick
		else
			echo "$pick"
			return 0
		fi
	done
}

loadSearchState() {
	local p
	files=$(<"$PDIFF_FILES_FILE")
	owned=$(<"$PDIFF_OWNED_FILE")
	while IFS= read -r p; do
		[[ -z $p ]] || unp[$p]=1
	done <"$PDIFF_FILES_FILE"
	while IFS= read -r p; do
		[[ -z $p ]] || newDirs[$p]=1
	done <"$PDIFF_NEW_DIRS_FILE"
	mapfile -t mounts <"$PDIFF_MOUNTS_FILE"
	for p in "${mounts[@]}"; do mountSet[$p]=1; done
}

searchEntries() {
	local cur=$1 query=$2 sortMode=$3
	loadSearchState
	if [[ $sortMode == state ]]; then
		entries "$cur" "$query" | LC_ALL=C sort -t $'\t' -k2n -k3n -k4f
	else
		entries "$cur" "$query" | LC_ALL=C sort -t $'\t' -k3n -k4f
	fi
}

main() {
	# zfs diff needs root
	[[ $EUID -eq 0 ]] || exec sudo "$0" "$@"

	local diff p
	diff=$(listNew)

	if [[ -z $diff ]]; then
		echo "nothing unpersisted"
		return 0
	fi
	mapfile -t mounts < <(findmnt -rno TARGET)
	for p in "${mounts[@]}"; do mountSet[$p]=1; done

	files=$(awk -F'\t' '$1 == "f" { print $2 }' <<<"$diff")
	owned=$(awk -F'\t' '$1 == "l" { print $2 }' <<<"$diff")
	while IFS= read -r p; do
		unp[$p]=1
	done <<<"$files"

	while IFS= read -r p; do
		newDirs[$p]=1
	done < <(awk -F'\t' '$1 == "d" { print $2 }' <<<"$diff")

	browse
}

if [[ ${1:-} == __search ]]; then
	searchEntries "$2" "$3" "$4"
else
	main "$@"
fi
