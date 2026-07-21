# Git cheat sheet — standard commands

This sheet uses complete Git command names and no aliases. Keep `git status`
visible throughout the workflow; it explains the current branch, staged
changes, unstaged changes, and untracked files.

## Mental model

```text
working tree  -- git add -->  index/staging area  -- git commit -->  repository
      ^                         |
      +---- git restore --------+
```

`HEAD` normally names the commit at the tip of the current branch.

## Identity, help, and configuration

```bash
git --version
git help status                  # manual page
git status --help                # same idea
git config --list --show-origin  # values and the file that supplied each
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --get user.email
```

Avoid copying a large global config from the internet. Add one setting only
after you understand its effect. Prefer repository `.gitattributes` for shared
line-ending rules rather than changing `core.autocrlf` blindly across machines.

## Create or obtain a repository

```bash
git init
git clone URL
git clone URL DIRECTORY
git remote -v
```

## Daily inspect → stage → commit loop

```bash
git status
git diff                          # working tree versus staged snapshot
git diff --staged                 # staged snapshot versus HEAD
git add PATH
git add --patch                   # interactively stage selected hunks
git status
git commit
git commit -m "Explain why this change exists"
git show                          # inspect the newest commit
```

`git add` copies the file's current content to the index. If you edit it again,
run `git add` again for the newer content to be included.

Avoid `git add .` until `git status` confirms everything below the current
directory belongs in one commit. `git add --patch` is excellent for learning
the staging model and building focused commits.

## History and search

```bash
git log
git log --oneline --decorate --graph --all
git log -- PATH
git log -S 'exact text' --all
git show COMMIT
git blame PATH
git diff COMMIT_A..COMMIT_B
```

## Branches

```bash
git branch                         # local branches
git branch --all                   # local and remote-tracking branches
git switch BRANCH
git switch -c feature/name         # create and switch
git branch -m new-name             # rename current branch
git merge feature/name
git branch -d feature/name         # delete only if merged
```

`git switch` changes branches; `git restore` restores paths. These focused
commands are clearer for learning than using `git checkout` for both jobs.

## Remotes and synchronization

```bash
git remote -v
git remote add origin URL
git fetch origin                   # download refs and objects; do not merge
git branch -vv                     # show upstream relationships
git pull --ff-only                 # fetch, then fast-forward or refuse
git push -u origin feature/name    # first push and set upstream
git push                           # later pushes using that upstream
git push --delete origin old-name
```

Use `git fetch` plus inspection when you want to understand incoming changes.
`git pull` performs integration as well as download; choose merge, rebase, or
`--ff-only` deliberately rather than accepting an unknown global default.

## Stash

```bash
git stash push -m "reason"
git stash push --include-untracked -m "reason"
git stash list
git stash show --patch 'stash@{0}'
git stash apply 'stash@{0}'        # keep stash entry
git stash pop                      # apply newest and drop if successful
git stash drop 'stash@{0}'
```

A temporary commit on a private branch is often easier to inspect and recover
than a large unnamed stash.

## Undo by intent

| Intent | Command | Effect |
|---|---|---|
| Discard unstaged changes in a path | `git restore PATH` | Destructive to uncommitted content |
| Unstage while keeping the file | `git restore --staged PATH` | Changes only the index |
| Correct the newest local commit | `git commit --amend` | Rewrites that commit |
| Undo a shared commit | `git revert COMMIT` | Creates a new inverse commit |
| Move local branch but keep changes staged | `git reset --soft COMMIT` | Rewrites local history |
| Find a lost commit | `git reflog` | Shows recent local reference movement |

Before undoing anything, run:

```bash
git status
git diff
git diff --staged
```

Avoid `git reset --hard`, `git clean -fd`, and force-pushing as routine cleanup.
They can permanently discard uncommitted or shared work. If you must rewrite a
remote branch you own, understand the collaboration impact and prefer
`git push --force-with-lease` over `--force`.

## Conflicts

```bash
git status                         # lists unmerged paths
git diff                           # conflict markers and stages
# edit each file and resolve <<<<<<<, =======, >>>>>>>
git add RESOLVED_PATH
git commit                         # finish a merge
git rebase --continue              # finish the current rebase step
git merge --abort
git rebase --abort
```

Choose `--abort` before making unrelated changes when you want to return to the
pre-operation state.

## Tags and releases

```bash
git tag
git tag -a v1.0.0 -m "Version 1.0.0"
git show v1.0.0
git push origin v1.0.0
git push origin --tags
```

## Useful advanced tools

```bash
git worktree add ../project-feature -b feature/name
git worktree list
git bisect start
git bisect bad
git bisect good KNOWN_GOOD_COMMIT
git maintenance run
git fsck
```

Run `git status` after every unfamiliar operation. Git usually tells you both
what state it is in and the native command for continuing or aborting it.

Official reference: <https://git-scm.com/docs/git>
