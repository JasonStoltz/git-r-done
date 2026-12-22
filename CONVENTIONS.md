# Conventions

The conventions for git-r-done commands. A **rule** is always followed. A **guideline** is the default: break it when following it would make a command awkward or unsafe, and say why in a comment.

## Do / Undo

**Guideline.** Adding a `u` undoes a command that changes something (`gs` → `gsu`).

## Show more

**Guideline.** Each extra letter on a command that only shows something shows more (`gl` → `gll` → `glll`).

## Printed before running

**Rule.** Every git command a shorthand stands for goes through `run`, so it's printed before it runs. Behind-the-scenes lookups, like `git rev-parse`, can run quietly.

## Our messages stand apart

**Rule.** git-r-done's own messages and questions go through `tell`, `ask` or `ask_for`, so they start with a yellow `┃` and can't be mistaken for a git command or its output. Commands to type go on indented lines, which `tell` colors cyan.

## Each character is a workflow step

**Guideline.** Each added character is the next step in a workflow (`g` → `grt` → `grt 1`).

## Show the result after a change

**Guideline.** Commands that change something end by showing the result (`ga` → `git status -s`). An undo shows the same result as its do command.

## List, then `n`

**Guideline.** A bare command shows a list, and the same command with `n` acts on item `n` (`gb` → `gb 2`).

## Empty targets prompt and list

**Guideline.** A command that needs a target, run without one, says how to give one and then shows the list to pick from (`gbd` → "Specify branch", then the branch list).

## Warn before losing work

**Rule.** Warn and ask before anything that can lose work, as `grt n` does before a hard reset.
