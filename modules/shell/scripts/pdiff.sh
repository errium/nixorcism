#!/usr/bin/env bash
set -euo pipefail

# root dataset that gets rolled back to @blank on boot
readonly dataset="zroot/root"

readonly cyan=$'\e[36m'
readonly red=$'\e[1;31m'
readonly green=$'\e[1;32m'
readonly yellow=$'\e[1;33m'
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

# created since @blank, tab-separated: kind, path
# kinds: d new dir, f unpersisted file, l symlink owned by nix or preservation
# -F file type, -H tab-separated, -h no \0ooo escaping
# zfs columns: change, type, path
listNew() {
	local diff links targets ownedPaths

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

# count per direct child of $1 (stdin: paths)
countBelow() {
	awk -v cur="$1" '
    index($0, cur) == 1 {
      rest = substr($0, length(cur) + 1)
      slash = index(rest, "/")
      if (slash) count[substr(rest, 1, slash - 1)]++
    }
    END { for (n in count) print n "\t" count[n] }
  '
}

# does $1 have a mount below it
hasMount() {
	local m
	for m in "${mounts[@]}"; do
		[[ $m == "$1"/* ]] && return 0
	done
	return 1
}

isEmpty() {
	[[ -z $(find "$1" -mindepth 1 -print -quit) ]]
}

# one level of $1, dirs first
# line format: full path (dirs end with /), tab, colored display
entries() {
	local cur=$1 base type link path n o group color info parent
	local -A cnt=() own=()

	while IFS=$'\t' read -r base n; do
		cnt[$base]=$n
	done < <(countBelow "$cur" <<<"$files")

	while IFS=$'\t' read -r base n; do
		own[$base]=$n
	done < <(countBelow "$cur" <<<"$owned")

	parent=${cur%/}
	parent=${parent%/*}/
	[[ $cur == / ]] || printf '%s\t../\n' "$parent"

	find "$cur" -mindepth 1 -maxdepth 1 -printf '%f\t%y\t%l\n' |
		while IFS=$'\t' read -r base type link; do
			path=$cur$base
			color= info=

			case $type in
			l)
				group=1 color=$cyan info="-> $link"
				;;
			d)
				group=0
				n=${cnt[$base]:-0}
				o=${own[$base]:-0}
				if [[ -n ${mountSet[$path]:-} ]]; then
					color=$green
				elif [[ -n ${newDirs[$path]:-} ]]; then
					if ((n > 0)); then
						if ((o > 0)) || hasMount "$path"; then
							color=$yellow info="($n)"
						else
							color=$red info="($n)"
						fi
					elif ((o > 0)) || hasMount "$path"; then
						color=$green
					else
						color=$red info="(empty)"
					fi
				elif ((n == 0)); then
					color=$green
				else
					color=$yellow info="($n)"
				fi
				path+=/ base+=/
				;;
			*)
				group=1
				[[ -z ${unp[$path]:-} ]] || color=$dim
				;;
			esac

			printf '%s\t%s\t%s\t%s\t%s\n' "$group" "$path" "$base" "$color" "$info"
		done |
		# C locale: dotfiles first, case-insensitive within the group
		LC_ALL=C sort -t $'\t' -k1,1n -k3,3f |
		# buffer everything first, column width depends on the longest name
		awk -F'\t' -v reset="$reset" '
      {
        path[NR] = $2; name[NR] = $3; color[NR] = $4; info[NR] = $5
        if (length($3) > width) width = length($3)
      }
      END {
        for (i = 1; i <= NR; i++)
          printf "%s\t%s%-*s%s  %s\n", path[i], color[i], width, name[i], reset, info[i]
      }
    '
}

browse() {
	local cur=/ pick

	# fzf runs the preview through $SHELL, force bash in case the login shell is fish
	export SHELL=$BASH

	local preview='
    if [ -d {1} ]; then ls -A --color=always -- {1}
    elif [ ! -s {1} ]; then echo "(empty)"
    elif grep -Iq . {1}; then head -n 60 -- {1}
    else echo "(binary)"
    fi'

	while true; do
		pick=$(
			entries "$cur" |
				fzf --ansi --no-sort --layout=reverse \
					--delimiter='\t' --with-nth=2 \
					--prompt='search > ' \
					--header="${dim}current path${reset}  ${bold}${cur}${reset}" \
					--preview="$preview" --preview-window='right:55%:wrap' |
				cut -f1
		) || return 0

		if [[ $pick == */ ]]; then
			cur=$pick
		else
			echo "$pick"
			return 0
		fi
	done
}

main() {
	# zfs diff needs root
	[[ $EUID -eq 0 ]] || exec sudo "$0" "$@"

	local diff p m
	diff=$(listNew)

	if [[ -z $diff ]]; then
		echo "nothing unpersisted"
		return 0
	fi

	files=$(awk -F'\t' '$1 == "f" { print $2 }' <<<"$diff")
	owned=$(awk -F'\t' '$1 == "l" { print $2 }' <<<"$diff")

	while IFS= read -r p; do
		unp[$p]=1
	done <<<"$files"

	while IFS= read -r p; do
		newDirs[$p]=1
	done < <(awk -F'\t' '$1 == "d" { print $2 }' <<<"$diff")

	mapfile -t mounts < <(findmnt -rno TARGET)
	for m in "${mounts[@]}"; do
		mountSet[$m]=1
	done

	browse
}

main "$@"
