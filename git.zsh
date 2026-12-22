this_directory="${${(%):-%x}:A:h}"
source "$this_directory/setup.zsh" || { unset this_directory; return 1 }

# Helpin'
# ex.
#  ghelp         ->  a table of every command and the git it runs
#  ghelp gb grt  ->  only commands starting with gb or grt
alias ghelp="${(q)this_directory}/scripts/commands.zsh"
unset this_directory # only needed while loading
# Loggin'
alias g="run 'git status -s'"
alias gg="run 'git status'"
alias ggg="run 'git status --ignored=matching -uall'" # every untracked file, plus ignored paths (ignored folders aren't expanded)
alias gl="run 'git log --oneline'"
alias gll="run 'git log'"
alias glll="run 'git log --stat'"
alias gld="_gld" # current directory, or the given paths. Breaks "show more" on purpose: a reminder of the -- path syntax
# Diffin'
alias gd="run 'git diff --stat'"
alias gdd="run 'git diff'"
alias gddd="run 'git diff HEAD'" # staged and unstaged
# Branchin'
alias gb="_gb" # branch - list, switch, or checkout
alias gbu="run 'git checkout -' && _gb_list" # last branch. Undoes a switch, not a create: delete a new branch with gbd
alias gbd="_gbd" # branch delete
alias gbdu="_gbdu" # undo the last branch delete
# Stashin'
alias gsl="_gsl" # git stash list / show
alias gs="run 'git add . && git stash' && run 'git stash list -n 3'"
alias gsu="_gsu" # git stash apply. Bare applies the latest, not a list: it undoes gs
# Addin'
alias ga="_ga" # git add
alias gau="_gau" # git restore --staged
# Pushin'
alias gpull="_gpull"
alias gpullu="_gpullu" # undo the last pull
alias gpush="_gpush"
alias gpushu="_gpushu" # print how to undo the last push
# Committin'
alias gc="_gc" # commit or commit -m
alias gac="_gac" # add, commit
alias gacu="_gacu" # undo gac: uncommit and unstage
alias gcp="_gcp" # commit, push
alias gcq="_gcq" # add, commit, push. q for quick
alias gacp="_gcq" # the same, named as steps: add, commit, push
alias gcu="_gcu" # undo last commit
alias gca="run 'git commit --amend --no-edit' && run 'git log --oneline -n 5'" # a is amend, after --amend, not add as in gac
alias gcam="run 'git commit --amend' && run 'git log --oneline -n 5'"
alias gcau="_gcau" # undo the last amend
# Undoin'
alias grt="_grt" # reflog, or git reset --hard HEAD@{n}
alias grtu="_grt 1" # I.e., undo the last hard reset
alias grts="_grts" # git reset --soft HEAD@{n}
alias grtsu="_grts 1" # I.e., undo the last soft reset
alias grbi="_grbi" # git rebase -i. No grbiu: in grt, pick the entry before "rebase (start)"
alias g_rebase_onto="_g_rebase_onto" # git rebase -i --onto. No undo, it's rare: in grt, pick the entry before "rebase (start)"


# ex.
#  gld          ->  git log -- .
#  gld git.zsh  ->  git log --follow -- git.zsh   (follows renames)
#  gld a b      ->  git log -- a b   (--follow takes exactly one path)
function _gld {
	if (( $# == 1 )); then
		run 'git log --follow --' "$1"
	else
		run 'git log --' "${@:-.}"
	fi
}

# ex.
#  gb             ->  git branch, numbered (see _gb_list)
#  gb 2           ->  git checkout <branch 2>
#                     git branch, numbered
#  gb my-branch   ->  git checkout my-branch
#                     git branch, numbered
#  gb new-branch  ->  No new-branch branch, create it? (y/n)
#                     git checkout -b new-branch
#                     git branch, numbered
function _gb {
	if [[ -z "$1" ]]; then
		_gb_list
	elif [[ "$1" == <-> ]]; then
		local branch
		branch=$(_gb_name "$1") || return
		run 'git checkout' "$branch" && _gb_list
	elif [[ "$1" == -* ]] || git rev-parse --verify --quiet "$1" >/dev/null ||
		[[ -n "$(git for-each-ref "refs/remotes/*/$1")" ]]; then
		run 'git checkout' "$@" && _gb_list
	elif ask "No $1 branch, create it?"; then
		run 'git checkout -b' "$@" && _gb_list
	fi
}

# ex.
#  _gb_list  ->  $ git branch --sort=-committerdate --sort=-HEAD
#                * main
#                  1 tester3
#                  2 tester2
function _gb_list {
	# Printed like run does; the numbers are added here, not by git
	print -r -- $'\e[32m''$ git branch --sort=-committerdate --sort=-HEAD'$'\e[0m'
	print -r -- $'\e[32m'"* $(git rev-parse --abbrev-ref HEAD)"$'\e[0m'

	local i=0 branch
	for branch in $(_gb_others); do
		print -r -- "  $((++i)) $branch"
	done
}

# ex.
#  _gb_others  ->  every branch but the current one, newest first
function _gb_others {
	# %(HEAD) is * for the current branch, so drop that line and the 2-char prefix
	git branch --sort=-committerdate --format='%(HEAD) %(refname:short)' | grep -v '^\*' | cut -c3-
}

# ex.
#  _gb_name 2  ->  the name of branch 2 in the gb list
function _gb_name {
	local -a branches=($(_gb_others))

	if [[ -z "$branches[$1]" ]]; then
		tell -u2 "No branch $1, run gb to see the numbers"
		return 1
	fi
	print -r -- "$branches[$1]"
}

# ex.
#  gbd my-branch ->  git branch -d my-branch
#                    Delete my-branch on origin too? (y/n)
#                    git push origin --delete my-branch
#                    git branch, numbered
#  gbd 2         ->  the same, for branch 2 in the gb list
#  gbd           ->  Specify branch. Ex:
#                      gbd 1
#                      gbd my-branch
#                    git branch, numbered
function _gbd {
	if [[ -z "$1" ]]; then
		tell -u2 'Specify branch. Ex:' '  gbd 1' '  gbd my-branch'
		_gb_list
		return 1
	fi

	local branch=$1
	if [[ "$1" == <-> ]]; then
		branch=$(_gb_name "$1") || return
	fi

	# Look these up first, deleting the branch removes them
	local remote=$(git config "branch.$branch.remote")
	local upstream=$(git config "branch.$branch.merge")
	local commit=$(git rev-parse --verify --quiet "refs/heads/$branch")

	run 'git branch -d' "$branch" || return

	# Remembered for gbdu: (repo branch commit remote upstream remote-deleted)
	GIT_R_DONE_DELETED=("$(git rev-parse --absolute-git-dir)" "$branch" "$commit" "$remote" "$upstream" "")

	# Only offer when the names match, so a branch tracking main can't delete main
	if [[ -n "$remote" && "$remote" != . && "$upstream" == "refs/heads/$branch" ]]; then
		if ask "Delete $branch on $remote too?"; then
			run 'git push' "$remote" --delete "$branch" && GIT_R_DONE_DELETED[6]=1
		fi
	fi

	_gb_list
}

# ex.
#  gbdu  ->  git branch my-branch <commit>   (the branch gbd just deleted)
#            git branch -u origin/my-branch my-branch   (if it had an upstream)
#            git branch, numbered
#  gbdu  ->  git branch my-branch <commit>   (after gbd also deleted it on origin)
#            Prints how to restore it on origin: git push -u origin my-branch
#            git branch, numbered
function _gbdu {
	local repo=$GIT_R_DONE_DELETED[1] name=$GIT_R_DONE_DELETED[2] commit=$GIT_R_DONE_DELETED[3]
	local remote=$GIT_R_DONE_DELETED[4] upstream=${GIT_R_DONE_DELETED[5]#refs/heads/} remote_deleted=$GIT_R_DONE_DELETED[6]

	if [[ -z "$repo" || "$repo" != "$(git rev-parse --absolute-git-dir 2>/dev/null)" ]]; then
		tell -u2 'gbdu: no deleted branch to restore in this repo'
		return 1
	fi

	run 'git branch' "$name" "$commit" || return
	unset GIT_R_DONE_DELETED

	# Pushing is outward-facing, so print it rather than run it, like gpushu
	if [[ -n "$remote_deleted" ]]; then
		tell "To restore it on $remote too, run:" "  git push -u $remote $name"
	elif [[ -n "$upstream" ]]; then
		# A remote of . means it tracked a local branch
		[[ "$remote" == . ]] || upstream="$remote/$upstream"
		run 'git branch -u' "$upstream" "$name"
	fi

	_gb_list
}

# ex.
#  ga           ->  git add .
#                   git status -s
#  ga a.txt b/  ->  git add a.txt b/
#                   git status -s
function _ga {
	run 'git add' "${@:-.}" && run 'git status -s'
}

# ex.
#  gau          ->  git restore --staged .
#                   git status -s
#  gau a.txt    ->  git restore --staged a.txt
#                   git status -s
function _gau {
	run 'git restore --staged' "${@:-.}" && run 'git status -s'
}

# ex.
#  gsu      ->  git stash apply   (git prints the status itself)
#                git stash list -n 3
#  gsu 1    ->  git stash apply stash@{1}
#                git stash list -n 3
function _gsu {
	if [[ "$1" == <-> ]]; then
		run 'git stash apply' "stash@{$1}"
	else
		run 'git stash apply' "$@"
	fi && run 'git stash list -n 3'
}

# ex.
#  gsl      ->  git stash list
#  gsl 1    ->  git stash show stash@{1}
function _gsl {
	if [[ "$1" == <-> ]]; then
		run 'git stash show' "stash@{$1}"
	else
		run 'git stash list' "$@"
	fi
}

# ex.
#  gc       ->  git commit
#              git log --oneline -n 5
#  gc "msg" ->  git commit -m "msg"
#              git log --oneline -n 5
function _gc {
	if [[ -z "$1" || "$1" == -* ]]; then
		run 'git commit'
	else
		run 'git commit -m' "$1"
	fi && run 'git log --oneline -n 5'
}

# ex.
#  gpull    ->  git pull
#              git log --oneline -n 5
function _gpull {
	run 'git pull' "$@" && run 'git log --oneline -n 5'
}

# ex.
#  gpullu   ->  git reset --keep ORIG_HEAD   (keeps uncommitted changes)
#              git log --oneline -n 5
function _gpullu {
	# ORIG_HEAD is only the pre-pull commit if the pull moved HEAD last
	if [[ "$(git reflog -n 1 --format=%gs)" != pull* ]]; then
		tell -u2 "gpullu: last action wasn't a pull"
		return 1
	fi

	run 'git reset --keep ORIG_HEAD' && run 'git log --oneline -n 5'
}

# ex.
#  gpush    ->  git push
#              git status -sb
function _gpush {
	run 'git push' "$@" && run 'git status -sb'
}

# ex.
#  gpushu   ->  Last push moved origin/main from abc123 to def456. To undo it, run:
#                 git push --force-with-lease=main:def456 origin abc123:main
#               Risk: ...
#
# Prints instead of runs: undoing a push rewrites history others may have pulled.
# The lease refuses unless the remote is still at the pushed commit, even after a fetch.
# Hashes, not origin/main@{1}, so a copied command stays right later.
# A push that created the branch isn't covered: undoing it means deleting the branch.
function _gpushu {
	local upstream
	upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null) || {
		tell -u2 'gpushu: this branch has no upstream'
		return 1
	}
	local remote=${upstream%%/*} branch=${upstream#*/} ref="refs/remotes/$upstream"

	if [[ "$(git reflog -n 1 --format=%gs "$ref")" != 'update by push' ]]; then
		tell -u2 "gpushu: last change to $upstream wasn't a push"
		return 1
	fi

	local old new
	old=$(git rev-parse --verify --quiet --short "$ref@{1}") || {
		tell -u2 "gpushu: the last push created $upstream; to undo it, delete the branch with:" "  git push $remote --delete $branch"
		return 1
	}
	new=$(git rev-parse --short "$ref")

	tell "Last push moved $upstream from $old to $new. To undo it, run:" \
		'' \
		"  git push --force-with-lease=$branch:$new $remote $old:$branch" \
		'' \
		"Risk: this rewrites $upstream. Anyone who pulled $new will have commits" \
		"the remote no longer has. Only do this if no one else uses this branch." \
		"Your local branch stays at $new; undo the commit with gcu or gacu."
}

# ex.
#  gcp        ->  git commit
#                 git log --oneline -n 5
#                 git push
#                 git status -sb
#  gcp "msg"  ->  git commit -m "msg"
#                 git log --oneline -n 5
#                 git push
#                 git status -sb
_gcp() {
	_gc "$1" && _gpush
}

# ex.
#  gac       ->  git add .
#                git commit
#                git log --oneline -n 5
#  gac "msg" ->  git add .
#                git commit -m "msg"
#                git log --oneline -n 5
function _gac {
	run 'git add .' && _gc "$1"
}

# ex.
#  gacu  ->  git reset HEAD~1
#            git log --oneline -n 5
#            git status -s
function _gacu {
	run 'git reset HEAD~1' && run 'git log --oneline -n 5' && run 'git status -s'
}

# ex.
#  gcq        ->  git add .
#                 git commit
#                 git log --oneline -n 5
#                 git push
#                 git status -sb
#  gcq "msg"  ->  git add .
#                 git commit -m "msg"
#                 git log --oneline -n 5
#                 git push
#                 git status -sb
_gcq() {
	run 'git add .' && _gc "$1" && _gpush
}

# ex.
#   gcu  ->  git reset --soft HEAD~1
#            git log --oneline -n 5
#            git status -s
_gcu() {
	run 'git reset --soft HEAD~1' && run 'git log --oneline -n 5' && run 'git status -s'
}

# ex.
#   gcau  ->  git reset --soft HEAD@{1}
#             git log --oneline -n 5
#             git status -s
_gcau() {
	# HEAD@{1} is only the pre-amend commit if the amend moved HEAD last
	if [[ "$(git reflog -n 1 --format=%gs)" != 'commit (amend)'* ]]; then
		tell -u2 "gcau: last action wasn't an amend"
		return 1
	fi

	run 'git reset --soft HEAD@{1}' && run 'git log --oneline -n 5' && run 'git status -s'
}

# ex.
#  grt 2         ->  Warn that uncommitted changes will be lost, continue? (y/n)
#                    git reset --hard HEAD@{2}
#                    git reflog -n 5
#  grt HEAD@{2}  ->  the same
#  grt           ->  Specify head. Ex:
#                      grt 1
#                      grt HEAD@{1}
#                    git reflog
function _grt {
	if [[ -z "$1" ]]; then
		tell -u2 'Specify head. Ex:' '  grt 1' '  grt HEAD@{1}'
		run 'git reflog'
		return 1
	fi

	local target=$1
	[[ "$1" == <-> ]] && target="HEAD@{$1}"

	# Bold white on red, louder than other messages
	echo
	tell $'\e[1;37;41m HARD RESET: uncommitted changes to tracked files will be lost. You should stash them first. \e[0m'
	if ask 'Continue?'; then
		run 'git reset --hard' "$target" && run 'git reflog -n 5'
	fi
}

# ex.
#  grts 2         ->  git reset --soft HEAD@{2}
#                     git status
#  grts HEAD@{2}  ->  the same
#  grts           ->  Specify head. Ex:
#                       grts 1
#                       grts HEAD@{1}
#                     git reflog
function _grts {
	if [[ -z "$1" ]]; then
		tell -u2 'Specify head. Ex:' '  grts 1' '  grts HEAD@{1}'
		run 'git reflog'
		return 1
	fi

	local target=$1
	[[ "$1" == <-> ]] && target="HEAD@{$1}"
	run 'git reset --soft' "$target" && run 'git status'
}

# ex.
#  grbi abc123  ->  git rebase -i abc123   (abc123 is the commit before the first one to change)
#                   git log --oneline -n 5
#  grbi --root  ->  git rebase -i --root   (every commit)
#                   git log --oneline -n 5
#  grbi         ->  Specify commit. Ex:
#                     grbi --root   (to change the first commit too)
#                     grbi abc123   (the commit before the first one to change)
#                   git reflog
function _grbi {
	if [[ -z "$1" ]]; then
		tell -u2 'Specify commit. Ex:' '  grbi --root   (to change the first commit too)' '  grbi abc123   (the commit before the first one to change)'
		run 'git reflog'
		return 1
	fi

	run 'git rebase -i' "$@" && run 'git log --oneline -n 5'
}

# ex.
#  g_rebase_onto  ->  git log --oneline -n 20
#                     The commit hash right before the first commit you want to move? abc123
#                     The final commit hash in the sequence you want to move? def456
#                     Branch you want to add these to? main
#                     git rebase -i --onto main abc123 def456
#                     git log --oneline -n 4   (the moved commits, plus main)
_g_rebase_onto() {
	local old_base commit_hash new_base
	run 'git --no-pager log --oneline -n 20'
	ask_for old_base 'The commit hash right before the first commit you want to move?'
	ask_for commit_hash 'The final commit hash in the sequence you want to move?'
	ask_for new_base 'Branch you want to add these to?'

	if [[ -z "$old_base" || -z "$commit_hash" || -z "$new_base" ]]; then
		tell -u2 'g_rebase_onto: all three answers are needed'
		return 1
	fi

	run 'git rebase -i --onto' "$new_base" "$old_base" "$commit_hash" || return
	run "git log --oneline -n $(( $(git rev-list --count "$new_base..HEAD") + 1 ))"
}
