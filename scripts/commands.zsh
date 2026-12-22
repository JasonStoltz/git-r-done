#!/usr/bin/env zsh
# Lists every git-r-done command and the git command(s) it runs, by dry-running
# the real code: each command is called with sample arguments while run, git and
# read are replaced by stand-ins, so no git runs. Comments in git.zsh aren't used.
#
# ex.
#  ghelp         ->  every command
#  ghelp gb grt  ->  only commands starting with gb or grt

setopt extended_glob
source "${0:A:h}/../git.zsh" || exit 1

# --- Stand-ins, replacing the real ones for the rest of this script ---

# ex.
#  run 'git add' 'a b'  ->  prints: git add 'a b'
function run {
	local cmd=$1
	shift
	(( $# )) && cmd+=" ${(j: :)${(@q-)@}}"
	print -r -- "$cmd"
}

# Answers yes, or fills the variable with its own name in capitals.
# ex.
#  read -q "?Sure? "         ->  prints: ? Sure?
#  read -r "new_base?Base? " ->  prints: ? Base?   (new_base=NEW_BASE)
function read {
	local spec=${@[-1]}
	local variable=${spec%%\?*}
	print -r -- $'\n'"? ${spec#*\?}"
	[[ -z $variable ]] || : ${(P)variable::=${(U)variable}}
}

# Quiet lookups, answered for a made-up repo. $last_action is its latest reflog entry.
# ex.
#  git rev-parse --abbrev-ref HEAD  ->  main
function git {
	case "$*" in
		('branch --sort'*) print -l '* main' '  branch-1' '  branch-2' ;;
		('config branch.'*.remote) print origin ;;
		('config branch.'*.merge) print "refs/heads/${${2#branch.}%.merge}" ;;
		('reflog '*) print -r -- "$last_action" ;;
		('rev-list --count'*) print 3 ;;
		('rev-parse --absolute-git-dir') print /repo ;;
		('rev-parse --abbrev-ref HEAD') print main ;;
		('rev-parse --abbrev-ref '*'@{u}') print origin/main ;;
		('rev-parse '*' new-name') return 1 ;;
		('rev-parse '*'@{1}') print OLD_COMMIT ;;
		('rev-parse '*) print COMMIT ;;
		('for-each-ref '*) ;;
		(*) print -u2 "commands.zsh: no stand-in for: git $*" ;;
	esac
}

GIT_R_DONE_DELETED=(/repo my-branch COMMIT) # as if gbd just ran

# --- Listing ---

# ex.
#  steps_of gbu    ->  git checkout -
#                      git branch --sort=-committerdate --sort=-HEAD
#  steps_of grt 2  ->  ? Continue? (y/n)
#                      git reset --hard 'HEAD@{2}'
#                      git reflog -n 5
function steps_of {
	local output last_action line
	# Some undos refuse unless the last action was the one they undo, so try each
	for last_action in pull 'commit (amend)' 'update by push'; do
		output=$(eval "$aliases[$1] ${(j: :)${(@q)@[2,-1]}}" 2>&1) && break
	done

	for line in ${(f)output}; do
		# Drop colors, the $ before printed commands, and the bar on our own messages
		line=${line//$'\e'\[[0-9;]#m/}
		line=${${line#\$ }//┃ /}
		case $line in
			('git '*|'? '*|'commands.zsh: '*) print -r -- "$line" ;;
			(' '##'git '*) print -r -- "${line##[[:space:]]#}   (printed, not run)" ;;
		esac
	done
}

all_names=()
for name in $GIT_R_DONE_NAMES; do
	# ghelp is this script
	[[ $name != ghelp ]] && (( $+aliases[$name] )) && all_names+=($name)
done
typeset -U names=($all_names)
if (( $# )); then
	names=()
	for prefix in $@; do
		matches=(${(M)all_names:#${(b)prefix}*})
		(( $#matches )) || { tell -u2 "No command starts with: $prefix"; exit 1 }
		names+=($matches)
	done
fi
table=() # "usage<TAB>step", usage empty on later steps, "-" between commands
tab=$'\t'

# ex.
#  add_rows 'gb 2' "$steps"  ->  table+=("gb 2<TAB>git checkout branch-2" ...)
function add_rows {
	local usage=$1 step
	for step in ${(f)2}; do
		table+=("$usage$tab$step")
		usage=
	done
}

for name in $names; do
	(( $+aliases[$name] )) || { tell -u2 "No such command: $name"; exit 1 }
	bare=$(steps_of $name)
	add_rows $name "${bare:-(no git command found)}"

	# Plain aliases just pass extra arguments along to git
	if [[ $aliases[$name] != 'run '* ]]; then
		# Show a sample argument only when it leads somewhere new
		one=$(steps_of $name name)
		[[ $one == *git* && $one != $bare ]] && add_rows "$name name" "$one" || one=

		number=$(steps_of $name 2)
		[[ $number == *git* && $number != $bare && $number != ${one//name/2} ]] &&
			add_rows "$name 2" "$number"

		new=$(steps_of $name new-name)
		[[ $new == *git* && $new != $bare && $new != ${one//name/new-name} ]] &&
			add_rows "$name new-name" "$new"

		two=$(steps_of $name name name2)
		[[ $two == *git* && $two != $bare && $two != $one && $two != ${one//name/name name2} ]] &&
			add_rows "$name name name2" "$two"
	fi
	table+=(-)
done

left=7 right=3
for row in ${table:#-}; do
	usage=${row%%$tab*} step=${row#*$tab}
	(( $#usage > left )) && left=$#usage
	(( $#step > right )) && right=$#step
done

[[ -t 1 ]] && green=$'\e[32m' bold=$'\e[1m' reset=$'\e[0m'
rule="+-${(l:left::-:)}-+-${(l:right::-:)}-+"

# ex.
#  print_row gd 'git diff --stat' $green  ->  | gd      | git diff --stat   |
function print_row {
	print -r -- "| $bold${(r:left:)1}$reset | $3${(r:right:)2}${3:+$reset} |"
}

print -r -- $rule
print_row Command Git $bold
print -r -- $rule
for row in $table; do
	if [[ $row == - ]]; then
		print -r -- $rule
		continue
	fi
	step=${row#*$tab}
	[[ $step == 'git '* ]] && color=$green || color=
	print_row "${row%%$tab*}" "$step" $color
done
