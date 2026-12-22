# Conventions audit

Which commands follow each convention in CONVENTIONS.md.

## Auditing

Read CONVENTIONS.md, compare every command in git.zsh with each convention, and update this file. Its headings match CONVENTIONS.md; keep them in step.

Start with `scripts/commands.zsh`, which shows the git each command runs. It assumes yes at prompts and tries only sample arguments, so still read the code.

- **Yes** lists commands that follow the convention. **No** lists commands it applies to that don't, each with a short reason. Leave out commands it doesn't apply to.
- Check an undo against its do command too, such as showing the same result.
- Revalidate existing entries, including ones marked deliberate or kept to revisit. Change one only if the code changed or its reason no longer holds.
- Then offer to walk through the No entries one at a time, each with options and a recommendation.

## Do / Undo

### Yes

- `gb n`, `gb name` / `gbu`
- `gbd` / `gbdu`
- `gs` / `gsu`
- `ga` / `gau`
- `gc` / `gcu`
- `gac` / `gacu`
- `gca`, `gcam` / `gcau`
- `grt n` / `grtu`
- `grts n` / `grtsu`
- `gpull` / `gpullu`
- `gpush` / `gpushu` (prints the undo instead of running it)

### No

- `gb new-branch`: `gbu` switches back but keeps the new branch (deliberate: delete it with `gbd`)
- `gcp`, `gcq`, `gacp`: no single undo (`gpushu`, then `gcu` or `gacu`)
- `grbi`: no undo (deliberate: in `grt`, pick the entry before "rebase (start)")
- `g_rebase_onto`: no undo (deliberate, it's rare: in `grt`, pick the entry before "rebase (start)")

## Show more

### Yes

- `g` / `gg` / `ggg`
- `gl` / `gll` / `glll`
- `gd` / `gdd` / `gddd`

### No

- `gld`: `d` narrows to the current directory instead of showing more (deliberate: a reminder of the `-- path` syntax)
- `gsl`: built on `gs`, which changes something; `l` means list here but log in `gl` (kept to revisit)

## Printed before running

### Yes

- `g`, `gg`, `ggg`, `gl`, `gll`, `glll`, `gld`
- `gd`, `gdd`, `gddd`
- `gs`, `gsu`, `gsl`
- `ga`, `gau`, `gc`, `gac`, `gacu`, `gcp`, `gcq`, `gacp`, `gcu`, `gca`, `gcam`, `gcau`, `gpull`, `gpullu`, `gpush`
- `grt`, `grtu`, `grts`, `grtsu`, `grbi`, `g_rebase_onto`
- `gb`, `gbu`, `gbd`, `gbdu` (the branch list prints its plain-git equivalent; the numbering runs quietly)

### No

- None

## Our messages stand apart

### Yes

- `gb new-branch`, `gbd`, `gbdu`, `gpullu`, `gcau`
- `grt`, `grts`, `grbi`, `g_rebase_onto`
- `ghelp`

### No

- `gb n`: "run gb to see the numbers" names a command inline, not on an indented line
- `gpushu`: "undo the commit with gcu or gacu" names commands inline, not on indented lines
- Loading (setup.zsh): the name-conflict error uses `print -u2`; `tell` isn't defined yet, and defining it first would flag its own name as taken

## Each character is a workflow step

### Yes

- `g` → `grt` → `grt n` (look, pick, reset)
- `ga` → `gac` → `gacp` (add, commit, push)
- `gc` → `gcp` (commit, push)

### No

- `gcq`: deliberate shorthand for `gacp`, for "quick"
- `gca`, `gcam`: deliberate, `a` is amend (after `--amend`), not add as in `gac`

## Show the result after a change

### Yes

- `gb n`, `gb name`, `gbu`, `gbd`, `gbdu`: the branch list
- `ga`, `gau`: `git status -s`
- `grt n`, `grtu`: `git reflog -n 5`
- `gs`, `gsu`: `git stash list -n 3`
- `gc`, `gac`, `gca`, `gcam`, `gpull`, `gpullu`: `git log --oneline -n 5`
- `g_rebase_onto`: `git log --oneline`, for the moved commits plus the new base
- `gcu`, `gacu`, `gcau`: `git log --oneline -n 5`, then `git status -s`
- `gpush`, `gcp`, `gcq`, `gacp`: `git status -sb`
- `grts n`, `grtsu`: `git status`
- `grbi`: `git log --oneline -n 5`

### No

- None

## List, then `n`

### Yes

- `gb` / `gb n`
- `gsl` / `gsl n`
- `grt` / `grt n` (see "Empty targets prompt and list")
- `grts` / `grts n` (see "Empty targets prompt and list")
- `gbd` / `gbd n` (see "Empty targets prompt and list")

### No

- `grbi`: bare shows the reflog, but `grbi n` isn't item `n`: it passes `n` to git as a commit (`grbi HEAD@{n}` works)
- `gsu`: bare `gsu` applies the latest stash; `n` comes from `gsl` (deliberate: it undoes `gs`)

## Empty targets prompt and list

### Yes

- `grt`, `grts`: "Specify head", then the reflog
- `grbi`: "Specify commit", then the reflog
- `gbd`: "Specify branch", then the branch list
- `g_rebase_onto`: the log, then prompts for the commits

### No

- None

## Warn before losing work

### Yes

- `grt n`, `grtu`: warn before a hard reset
- `gpushu`: prints the force-push and its risk instead of running it
- `gbd`: asks before deleting the remote branch; the local delete uses `-d`, which refuses unmerged branches

### No

- None
