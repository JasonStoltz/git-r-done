# Before we can use these, we gotta make sure that stuff
# like `gc` etc. are available.
function check_for_name_conflicts {
	local -a defined_names
	# Every name defined in this folder's .zsh files (%x is this file, not git.zsh)
	defined_names=($(sed -nE 's/^(alias|function) ([A-Za-z0-9_]+).*/\2/p; s/^([A-Za-z0-9_]+)\(\).*/\1/p' ${${(%):-%x}:A:h}/*.zsh))

	# Already loaded, so the names are our own
	if (( $#GIT_R_DONE_NAMES )); then
		GIT_R_DONE_NAMES+=($defined_names)
		return
	fi

	# Skip this function, which is defined by now
	local taken_names=$(whence -w ${defined_names:#check_for_name_conflicts} | grep -v ': none$')
	if [[ -n $taken_names ]]; then
		print -u2 "git-r-done shorthands couldn't be loaded because these names are already taken by something on your system:\n$taken_names"
		return 1
	fi
	# Remembered for unload_git_r_done, -U drops duplicates
	typeset -gaU GIT_R_DONE_NAMES=($defined_names)
}
check_for_name_conflicts || return 1

# ex.
#   run 'git status' -> prints "$ git status" in green, then runs it
function run {
	local cmd="$1"
	shift
	# Quote the extra args so spaces survive the eval
	(( $# )) && cmd+=" ${(j: :)${(@q-)@}}"
	print -r -- $'\e[32m'"\$ $cmd"$'\e[0m'
	eval "$cmd"
}

# Our own messages carry a yellow bar, so they stand apart from git commands and output.
# ex.
#   tell 'Specify head. Ex:' '  grt 1'  ->  ┃ Specify head. Ex:   (first line bold)
#                                           ┃   grt 1            (indented lines, commands to type, in cyan)
#   tell -u2 'gcau: no amend'           ->  the same, on stderr
function tell {
	local fd=1 line
	[[ "$1" == -u2 ]] && { fd=2; shift }
	print -u$fd -r -- $'\e[33m┃\e[0m \e[1m'"$1"$'\e[0m'
	for line in "${@[2,-1]}"; do
		[[ "$line" == ' '* ]] && line=$'\e[36m'"$line"$'\e[0m'
		print -u$fd -r -- $'\e[33m┃\e[0m '"$line"
	done
}

# ex.
#   ask 'Continue?'  ->  ┃ Continue? (y/n)   (question in bold yellow)
#                        succeeds on y
function ask {
	read -q "?"$'\e[33m┃\e[0m \e[1;33m'"$1 (y/n) "$'\e[0m'
	local answer=$?
	echo
	return $answer
}

# ex.
#   ask_for base 'Branch?'  ->  ┃ Branch? main   (sets base=main)
function ask_for {
	read -r "$1?"$'\e[33m┃\e[0m \e[1;33m'"$2 "$'\e[0m'
}

# ex.
#   unload_git_r_done && source git.zsh ->
#     remove every git-r-done alias and function
#     load them again from the file
function unload_git_r_done {
	local name
	for name in $GIT_R_DONE_NAMES; do
		unalias $name 2>/dev/null
		unfunction $name 2>/dev/null
	done
	unset GIT_R_DONE_NAMES
}