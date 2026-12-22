# AGENTS.md

## Shell functions

Put a comment above each function you write, showing simple usage examples:

```sh
# gb -> git branch
# gb my-branch -> git checkout my-branch
# gb new-branch -> 
#   No new-branch branch, create it? (y/n)
#   git checkout -b new-branch
```

Multi-step commands get one indented line per step, as `gb new-branch` does.

Follow CONVENTIONS.md: its rules are required, its guidelines are defaults you may break with a reason in a comment. To audit commands against it, follow CONVENTIONS_AUDIT.md.

Documentation on README.md and CONVENTIONS.md must be kept in sync with code. CONVENTIONS_AUDIT.md is updated only by audits.

