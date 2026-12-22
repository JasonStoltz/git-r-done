# git-r-done

Git shorthands for zsh.

- NOTE: This is mainly a personal project, but I use it every day so it gets tested pretty thoroughly. Feel free to use or contribute.
- NOTE: I didn't know about [https://github.com/ohmyzsh/ohmyzsh/tree/master](https://github.com/ohmyzsh/ohmyzsh/tree/master) when I started this. It's quite similar.

These follow certain [CONVENTIONS.md](CONVENTIONS.md) meant to save time and thinking:
- Super concise: `g`, `gc`, etc.
- More chars, more detail. `g`, `gg`, `ggg`
- Undo most anything by adding a "u": `gc` and `gcu`
- Character additions usually mirror workflows (`g` → `grt` → `grt 1`)
- Commands provide context to progress workflows without docs
- Not a comprehensive replacement, only support the tedious or tricky.

## Adding commands

Follow the conventions in [CONVENTIONS.md](CONVENTIONS.md).

## Install

Add to your `~/.zshrc`, using the path to your clone:

```sh
source /path/to/git-r-done/git.zsh
```

If any shorthand name is already taken, such as by oh-my-zsh's git plugin, nothing loads and the conflicting names are listed.

## Usage

Every command prints its git command before running it, in green after a `$`. Commands that change something then show the result, such as `git status -s` after `ga`. Messages and questions from git-r-done itself start with a yellow `┃`.

### Help

| Command | Does |
| --- | --- |
| `ghelp [prefixes]` | Show the git each command runs, or only commands starting with the given prefixes, like `ghelp gb grt` |

### Log

| Command | Does |
| --- | --- |
| `g` | `git status -s` |
| `gg` | `git status` |
| `ggg` | `git status --ignored=matching -uall`: also every untracked file, and ignored paths |
| `gl` | `git log --oneline` |
| `gll` | `git log` |
| `glll` | `git log --stat` |
| `gld [paths]` | `git log -- .` (current directory), or the given paths; one path follows renames |

### Diff

Each takes optional paths, like `gdd git.zsh`.

| Command | Does |
| --- | --- |
| `gd` | `git diff --stat` |
| `gdd` | `git diff` |
| `gddd` | `git diff HEAD` (staged and unstaged) |

### Branch

| Command | Does |
| --- | --- |
| `gb` | List branches, current first, then numbered by most recent commit |
| `gb n` | Switch to branch `n` |
| `gb name` | Switch to a branch, or offer to create it and then list branches |
| `gbu` | Switch to the last branch |
| `gbd name\|n` | Delete a branch, then offer to delete it on the remote |
| `gbdu` | Restore the branch `gbd` just deleted, with its upstream. Prints how to restore it on the remote |

### Stash

| Command | Does |
| --- | --- |
| `gs` | Add all and stash |
| `gsl [n]` | List stashes, or show stash `n` |
| `gsu [n]` | Apply the latest stash, or stash `n` |

### Add, commit, push

| Command | Does |
| --- | --- |
| `ga [paths]` | `git add .`, or the given paths |
| `gau [paths]` | `git restore --staged .`, or the given paths |
| `gc ["msg"]` | Commit |
| `gac ["msg"]` | Add all and commit |
| `gacu` | Undo `gac`: uncommit and unstage its changes |
| `gcp ["msg"]` | Commit and push |
| `gcq ["msg"]` | Add, commit, and push |
| `gacp ["msg"]` | Same as `gcq` |
| `gcu` | Undo the last commit, keeping its changes staged |
| `gca` | Amend, keeping the message |
| `gcam` | Amend and edit the message |
| `gcau` | Undo the last amend, keeping its changes staged |
| `gpull` | `git pull` |
| `gpullu` | Undo the last pull, keeping uncommitted changes |
| `gpush` | `git push` |
| `gpushu` | Print the command that undoes the last push, and its risk |

### Undo

| Command | Does |
| --- | --- |
| `grt` | Say how to give a target, then show the reflog to pick it from |
| `grt n` | Hard reset to `HEAD@{n}`, or to a target like `HEAD@{1}`, after confirming |
| `grts n` | Soft reset to `HEAD@{n}`, or to a target like `HEAD@{1}` |
| `grtsu` | Undo the last soft reset (same as `grts 1`) |
| `grtu` | Undo the last hard reset (same as `grt 1`) |
| `grbi` | Say how to give a target, then show the reflog to pick it from |
| `grbi hash` | Interactive rebase of the commits after `hash`, or every commit with `grbi --root` |
| `g_rebase_onto` | Interactive `git rebase --onto`, with prompts |

### Reload

| Command | Does |
| --- | --- |
| `unload_git_r_done` | Remove all shorthands; `source` again to reload |
