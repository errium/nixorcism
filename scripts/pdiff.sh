#!/usr/bin/env bash
set -euo pipefail

# NOTE: This script (pdiff.sh) was ~almost~ ENTIRELY vibecoded,
# because I didn't want to write it all myself.
# Keep that in mind when reading, referencing or porting it.

# ┏━╸┏━┓┏┓╻┏━╸╻┏━╸
# ┃  ┃ ┃┃┗┫┣╸ ┃┃╺┓
# ┗━╸┗━┛╹ ╹╹  ╹┗━┛
# Root dataset that gets rolled back to @blank on boot.
readonly DATASET="zroot/root"
readonly PERSIST_DATASET="${DATASET%/*}/persistent"

# Pseudo filesystems and datasets that live outside of the rollback, never interesting.
readonly -a EXCLUDED_ROOTS=(/dev /nix /persistent /proc /run /sys /tmp)

# Commands the script cannot work without.
readonly -a REQUIRED_COMMANDS=(awk file find findmnt fzf grep xargs zfs)

readonly B=$'\033[1m'     # Bold
readonly D=$'\033[2m'     # Dim
readonly R=$'\033[1;31m'  # Bold red
readonly G=$'\033[1;32m'  # Bold green
readonly Y=$'\033[1;33m'  # Bold yellow
readonly BL=$'\033[1;34m' # Bold blue
readonly C=$'\033[36m'    # Cyan
readonly W=$'\033[37m'    # White
readonly DW=$'\033[2;37m' # Dim white
readonly RST=$'\033[0m'   # Reset

# Nerd font glyphs as raw bytes: folder, file, symlink.
readonly ICON_DIR=$'\xef\x81\xbb'
readonly ICON_FILE=$'\xef\x85\x9b'
readonly ICON_LINK=$'\xef\x92\x81'

# Filled in by init_state, INDEX_FILE is exported so the fzf reload sees it.
STATE_DIR=
DIFF_FILE=
LINKS_FILE=
LIST_FILE=
MOUNTS_FILE=
OWNED_FILE=
INDEX_FILE=${INDEX_FILE:-}

# ╻ ╻╺┳╸╻╻  ┏━┓
# ┃ ┃ ┃ ┃┃  ┗━┓
# ┗━┛ ╹ ╹┗━╸┗━┛
print_status() {
	local status=$1
	local message=$2
	local color icon

	case "$status" in
	"OK") color=$G icon="*" ;;
	"FAILED") color=$R icon="X" ;;
	"INFO") color=$C icon="i" ;;
	*) color=$B icon=$status ;;
	esac

	echo -e "${color}${icon}${RST} ${D}|${RST} ${B}${message}${RST}"
}

# ┏━╸╻ ╻┏━╸┏━╸╻┏ ┏━┓
# ┃  ┣━┫┣╸ ┃  ┣┻┓┗━┓
# ┗━╸╹ ╹┗━╸┗━╸╹ ╹┗━┛
check_command() {
	if ! command -v "$1" >/dev/null 2>&1; then
		print_status "FAILED" "$1 is not available"
		exit 1
	fi
}

check_dependencies() {
	local cmd

	for cmd in "${REQUIRED_COMMANDS[@]}"; do
		check_command "$cmd"
	done
}

check_snapshot() {
	if ! zfs list -H -t snapshot -o name "$DATASET@blank" >/dev/null 2>&1; then
		print_status "FAILED" "Snapshot $DATASET@blank not found"
		exit 1
	fi
}

# ┏━┓╺┳╸┏━┓╺┳╸┏━╸
# ┗━┓ ┃ ┣━┫ ┃ ┣╸
# ┗━┛ ╹ ╹ ╹ ╹ ┗━╸
init_state() {
	STATE_DIR=$(mktemp -d /tmp/pdiff.XXXXXX)
	DIFF_FILE=$STATE_DIR/diff
	LINKS_FILE=$STATE_DIR/links
	LIST_FILE=$STATE_DIR/list
	MOUNTS_FILE=$STATE_DIR/mounts
	OWNED_FILE=$STATE_DIR/owned
	INDEX_FILE=$STATE_DIR/index
	export INDEX_FILE
}

cleanup() {
	rm -rf -- "$STATE_DIR"
}

# Created entries since @blank, tab-separated: type, path.
# -F file type, -H tab-separated, -h no \0ooo escaping.
# zfs columns: change, type, path.
collect_diff() {
	zfs diff -FHh "$DATASET@blank" "$DATASET" |
		awk -F'\t' '$1 == "+" { print $2 "\t" $3 }' >"$DIFF_FILE"
}

# Symlinks owned by nix or preservation are recreated on every boot, nothing to lose there.
resolve_owned() {
	awk -F'\t' '$1 == "@" { print $2 }' "$DIFF_FILE" >"$LINKS_FILE"

	if [[ ! -s $LINKS_FILE ]]; then
		: >"$OWNED_FILE"
		return
	fi

	# One readlink for all links, forking per link is slow.
	xargs -d '\n' -a "$LINKS_FILE" readlink -m -- |
		paste "$LINKS_FILE" - |
		awk -F'\t' '$2 ~ "^/(nix/store|persistent)/" { print $1 }' >"$OWNED_FILE"
}

# One pass over everything, so browsing never has to recount anything.
# Index line: path, flags, unpersisted files below, owned links below.
# Flags: N new dir, F unpersisted file, M mountpoint, B mount somewhere below.
build_index() {
	findmnt -rn -o TARGET,SOURCE | awk '{ print $1 "\t" $2 }' >"$MOUNTS_FILE"

	awk -F'\t' \
		-v excluded="${EXCLUDED_ROOTS[*]}" \
		-v persist_dataset="$PERSIST_DATASET" \
		-v owned_file="$OWNED_FILE" \
		-v mounts_file="$MOUNTS_FILE" '
		BEGIN { ex_n = split(excluded, ex, " ") }

		function is_excluded(p,   i) {
			for (i = 1; i <= ex_n; i++)
				if (p == ex[i] || index(p, ex[i] "/") == 1)
					return 1
			return 0
		}

		# Bump every strict ancestor of path, root included.
		function climb(path, arr,   n, parts, i, cur) {
			n = split(path, parts, "/")
			arr["/"]++
			cur = ""
			for (i = 2; i < n; i++) {
				cur = cur "/" parts[i]
				arr[cur]++
			}
		}

		FILENAME == owned_file { owned[$0]; next }

		FILENAME == mounts_file {
			target = $1
			source = substr($0, length(target) + 2)
			mount[target]
			if (source == persist_dataset || index(source, persist_dataset "[") == 1)
				persistent_mount[target]
			if (target != "/") climb(target, below)
			next
		}

		{
			type = $1
			path = $2
			if (is_excluded(path)) next
			if (type == "/") { newdir[path]; next }
			if (path in owned) { climb(path, owned_cnt); next }
			if (!(path in persistent_mount)) {
				unpersisted[path]
				climb(path, file_cnt)
			}
		}

		END {
			for (p in newdir) seen[p]
			for (p in unpersisted) seen[p]
			for (p in mount) seen[p]
			for (p in below) seen[p]
			for (p in file_cnt) seen[p]
			for (p in owned_cnt) seen[p]
			for (p in seen) {
				flags = (p in newdir ? "N" : "") (p in unpersisted ? "F" : "") \
					(p in mount ? "M" : "") (p in below ? "B" : "")
				print p "\t" flags "\t" (file_cnt[p] + 0) "\t" (owned_cnt[p] + 0)
			}
		}
	' "$OWNED_FILE" "$MOUNTS_FILE" "$DIFF_FILE" >"$INDEX_FILE"
}

# Unpersisted files below $1, straight from the index.
count_changed() {
	local path=${1%/}

	awk -F'\t' -v path="${path:-/}" '
		$1 == path { print $3; found = 1; exit }
		END { if (!found) print 0 }
	' "$INDEX_FILE"
}

# ┏━╸┏┓╻╺┳╸┏━┓╻┏━╸┏━┓
# ┣╸ ┃┗┫ ┃ ┣┳┛┃┣╸ ┗━┓
# ┗━╸╹ ╹ ╹ ╹┗╸╹┗━╸┗━┛
escape_glob() {
	local s=$1

	s=${s//\\/\\\\}
	s=${s//\*/\\*}
	s=${s//\?/\\?}
	s=${s//\[/\\[}
	printf '%s' "$s"
}

# Raw filesystem entries, tab-separated: path, find type (d, f, l, ...).
# Browsing lists one level, searching stays on the filesystem of $1 so mounts like /storage are never walked.
list_fs() {
	local cur=$1 query=$2
	local start=${cur%/}
	local root
	local -a prune=(-path "${EXCLUDED_ROOTS[0]}")

	start=${start:-/}

	if [[ -z $query ]]; then
		{ find "$start" -mindepth 1 -maxdepth 1 -printf '%p\t%y\n' 2>/dev/null || true; }
		return
	fi

	for root in "${EXCLUDED_ROOTS[@]:1}"; do
		prune+=(-o -path "$root")
	done

	# Match against the part below cur only.
	{
		find "$start" -xdev -mindepth 1 '(' "${prune[@]}" ')' -prune -o \
			-ipath "$(escape_glob "$cur")*$(escape_glob "$query")*" \
			-printf '%p\t%y\n' 2>/dev/null || true
	}
}

# One level of $1, or a recursive search below it when a query is given.
# Line format: path, rank, group, name, then the three colored display fields.
# Ranks: 0 lost, 1 mixed, 2 persisted, 3 link. Groups: 0 dirs, 1 everything else.
entries() {
	local cur=$1 query=${2:-} sort_mode=${3:-name}
	local parent=${cur%/}
	local -a sort_keys=('-k3,3n' '-k4,4f')

	parent=${parent%/*}/
	if [[ $sort_mode == state ]]; then
		sort_keys=('-k2,2n' '-k3,3n' '-k4,4f')
	fi

	if [[ $cur != / ]]; then
		printf '%s\t-1\t0\t../\t\t\t%s../%s\n' "$parent" "$BL" "$RST"
	fi

	list_fs "$cur" "$query" |
		awk -F'\t' \
			-v cur="$cur" \
			-v index_file="$INDEX_FILE" \
			-v excluded="${EXCLUDED_ROOTS[*]}" \
			-v c_red="$R" -v c_green="$G" -v c_yellow="$Y" -v c_cyan="$C" \
			-v c_white="$W" -v c_dim_white="$DW" -v rst="$RST" \
			-v icon_dir="$ICON_DIR" -v icon_file="$ICON_FILE" -v icon_link="$ICON_LINK" '
			BEGIN { ex_n = split(excluded, ex, " ") }

			function is_excluded(p,   i) {
				for (i = 1; i <= ex_n; i++)
					if (p == ex[i] || index(p, ex[i] "/") == 1)
						return 1
				return 0
			}

			FILENAME == index_file {
				flags[$1] = $2
				cnt[$1] = $3
				own[$1] = $4
				next
			}

			{
				path = $1
				type = $2
				if (is_excluded(path)) next
				name = substr(path, length(cur) + 1)

				if (type == "l") {
					group = 1; rank = 3; sym = "@"; color = c_cyan; icon = icon_link
				} else if (type == "d") {
					group = 0; icon = icon_dir
					f = flags[path]
					n = cnt[path] + 0
					kept = (own[path] + 0 > 0 || index(f, "B") > 0)

					if (index(f, "M"))
						state = "kept"
					else if (index(f, "N"))
						state = (n > 0 ? (kept ? "mixed" : "lost") : (kept ? "kept" : "lost"))
					else
						state = (n > 0 ? "mixed" : "kept")

					if (state == "lost")       { rank = 0; sym = "!"; color = c_red }
					else if (state == "mixed") { rank = 1; sym = "~"; color = c_yellow }
					else                       { rank = 2; sym = "+"; color = c_green }

					path = path "/"
					name = name "/"
				} else {
					group = 1; icon = icon_file
					if (index(flags[path], "F")) { rank = 0; sym = "!"; color = c_dim_white }
					else                         { rank = 2; sym = "+"; color = c_white }
				}

				printf "%s\t%d\t%d\t%s\t%s%s%s\t%s%s%s\t%s%s%s\n",
					path, rank, group, name, color, sym, rst, color, icon, rst, color, name, rst
			}
		' "$INDEX_FILE" - |
		LC_ALL=C sort -t $'\t' "${sort_keys[@]}"
}

# ┏┓ ┏━┓┏━┓╻ ╻┏━┓┏━╸┏━┓
# ┣┻┓┣┳┛┃ ┃┃╻┃┗━┓┣╸ ┣┳┛
# ┗━┛╹┗╸┗━┛┗┻┛┗━┛┗━╸╹┗╸
browse() {
	local cur=/ sort_mode=name next_mode query='' changed header footer
	local output key selected preview preview_window reload_cmd
	local -a lines

	# fzf runs previews and reloads through $SHELL, force bash in case the login shell is fish.
	export SHELL=$BASH

	preview='
		if [ -d {1} ]; then ls -A --color=always -- {1}
		elif [ ! -s {1} ]; then echo "(empty file)"
		elif grep -Iq . {1}; then head -n 60 -- {1}
		else file -- {1}
		fi'

	# shellcheck disable=SC2016
	preview_window='
		if [ "${FZF_COLUMNS:-0}" -lt 130 ]; then
			echo "change-preview-window(up,50%,wrap)"
		else
			echo "change-preview-window(right,50%,wrap)"
		fi'

	while true; do
		changed=$(count_changed "$cur")
		if [[ $sort_mode == name ]]; then next_mode=state; else next_mode=name; fi

		header="${B}path:${RST} ${cur}"$'\n'"${B}changed files:${RST} ${changed}"$'\n'"${B}sort:${RST} ${sort_mode}"
		footer="${D}ctrl-s - switch to ${next_mode} sorting${RST}"

		# Debounced, fzf kills the previous reload when a new one starts.
		printf -v reload_cmd 'sleep 0.15; %q __search %q {q} %q' "$0" "$cur" "$sort_mode"

		# Through a file, a pipe would make fzf racing with SIGPIPE under pipefail.
		entries "$cur" "$query" "$sort_mode" >"$LIST_FILE"

		output=$(
			fzf --ansi --no-sort --layout=reverse --scheme=path \
				--delimiter='\t' --with-nth=5.. --tabstop=2 \
				--header="$header" --header-first --header-border --header-label='pdiff' \
				--footer="$footer" --footer-border --footer-label='binds' \
				--preview="$preview" --preview-window='right:50%:wrap' \
				--bind="resize,start:transform:$preview_window" \
				--bind="change:reload:$reload_cmd" \
				--print-query --expect=ctrl-s --query="$query" <"$LIST_FILE"
		) || return 0

		mapfile -t lines <<<"$output"
		query=${lines[0]:-}
		key=${lines[1]:-}
		selected=${lines[2]:-}

		if [[ $key == ctrl-s ]]; then
			sort_mode=$next_mode
			continue
		fi

		[[ -n $selected ]] || return 0

		if [[ ${selected%%$'\t'*} == */ ]]; then
			cur=${selected%%$'\t'*}
			query=''
		else
			echo "${selected%%$'\t'*}"
			return 0
		fi
	done
}

# ┏┳┓┏━┓╻┏┓╻
# ┃┃┃┣━┫┃┃┗┫
# ╹ ╹╹ ╹╹╹ ╹
main() {
	# Entry point for the fzf reload, state comes from the exported INDEX_FILE.
	if [[ ${1:-} == __search ]]; then
		entries "${2:-/}" "${3:-}" "${4:-name}"
		return
	fi

	# zfs diff needs root.
	if [[ $EUID -ne 0 ]]; then
		check_command sudo
		exec sudo "$0" "$@"
	fi

	check_dependencies
	check_snapshot

	init_state
	trap cleanup EXIT

	collect_diff
	if [[ ! -s $DIFF_FILE ]]; then
		print_status "OK" "Nothing unpersisted"
		return 0
	fi

	resolve_owned
	build_index
	browse
}

main "$@"
