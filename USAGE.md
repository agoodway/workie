# Using Workie

Workie manages Git worktrees. It creates a worktree for each branch, copies the files you configure into it, and runs your hooks. See [README.md](README.md) for the full command and flag reference.

## Install

You need Git.

Download a binary for Linux (x86-64, arm64) or Apple Silicon Macs from the [latest release](https://github.com/agoodway/workie/releases/latest), or build from source:

```bash
git clone https://github.com/agoodway/workie.git
cd workie
make install   # to ~/.local/bin; set PREFIX to change it
```

Building needs [Blood](https://github.com/anomalyco/blood) 0.0.22 and Clang 16+ (on macOS, the Xcode Command Line Tools). Intel Macs and Windows are not supported.

## First worktree

Run these commands from inside your Git repository.

```bash
# Write a starter .workie.yaml, then edit it for your project
workie init

# Create the branch and its worktree, copy files, run post_create hooks
workie begin feature/new-feature

# See every worktree
workie --list

# Run pre_remove hooks, then remove the worktree
workie finish feature/new-feature
```

`workie begin` puts the worktree next to your repository, at `<repo>-worktrees/<branch>/`. Without a branch name, it generates one such as `feature/work-20260102-150405`.

If the worktree for that branch already exists, `begin` reuses it and does not copy files or run hooks again. If the branch exists without a worktree at that path, `begin` stops with an error.

`workie finish` keeps the branch and refuses to remove a worktree with uncommitted changes. Two flags change that:

```bash
workie finish feature/old-work --prune-branch   # also delete the branch, if merged
workie finish feature/old-work --force          # discard uncommitted changes
```

Used together, the flags delete the branch even if it is not merged.

## Worktrees created by another tool

Use `setup` and `cleanup` when another tool, such as Codex, creates and removes the worktree. `setup` copies files and runs `post_create` hooks. `cleanup` runs `pre_remove` hooks and checks for uncommitted changes. Neither one adds or removes a worktree or branch.

```bash
workie setup --source-tree-path /repo --worktree-path /path/to/worktree
workie cleanup --source-tree-path /repo --worktree-path /path/to/worktree
workie cleanup --source-tree-path /repo --worktree-path /path/to/worktree --force   # skip the uncommitted-changes check
```

Without the path flags, both commands read `CODEX_SOURCE_TREE_PATH` and `CODEX_WORKTREE_PATH`.

## Configuration

Workie reads `.workie.yaml` or `workie.yaml` from the repository root. `begin` and `finish` also look in the current directory if the root has neither. Every setting is optional.

```yaml
# Paths relative to the repository root
files_to_copy:
  - .env.example
  - config/

hooks:
  # Run in the new worktree
  post_create:
    - "npm install"
  # Run in the worktree before it is removed
  pre_remove:
    - "docker compose down"
  # Limit for each command (default: 5)
  timeout_minutes: 10
```

Workie reports a missing file or a failed hook, then continues with the command.

Git already checks out tracked files in a new worktree, so `files_to_copy` is most useful for untracked files such as `.env`.

### Node.js

```yaml
files_to_copy:
  - .env
hooks:
  post_create:
    - "npm install"
```

### Go

```yaml
files_to_copy:
  - .env
hooks:
  post_create:
    - "go mod download"
```

### Python

```yaml
files_to_copy:
  - .env
hooks:
  post_create:
    - "python3 -m venv .venv"
    - ".venv/bin/pip install -r requirements.txt"
```

## Troubleshooting

| Error | Fix |
|---|---|
| `not in a git repository` | Run the command from inside a Git repository. |
| `branch '<name>' already exists` | Choose another name, or delete the branch if you no longer need it. |
| `worktree has uncommitted changes` | Commit or stash the changes, or pass `--force`. |
| `worktree has a detached HEAD` | Check out a branch in the worktree before running `setup` or `cleanup`. |
