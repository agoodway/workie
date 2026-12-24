# Workie

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub release](https://img.shields.io/github/release/agoodway/workie.svg)](https://github.com/agoodway/workie/releases/latest)

A developer CLI for Git worktree management.

## Install

You need Git. Set `asset` to the binary for your machine, then download it to `~/.local/bin`:

| Machine | `asset` | Needs |
|------|-------------|-------------|
| Apple Silicon Mac | `workie-darwin-arm64` | macOS 15+ |
| Linux x86-64 | `workie-linux-amd64` | glibc 2.34+ (Ubuntu 22.04, Debian 12) |
| Linux arm64 | `workie-linux-arm64` | glibc 2.34+ (Ubuntu 22.04, Debian 12) |

```bash
asset=workie-linux-amd64
mkdir -p ~/.local/bin
curl -fL -o ~/.local/bin/workie "https://github.com/agoodway/workie/releases/latest/download/$asset"
chmod +x ~/.local/bin/workie
~/.local/bin/workie --version
```

Add `~/.local/bin` to your `PATH` if it isn't there already. Every [release](https://github.com/agoodway/workie/releases/latest) also has a `checksums.txt` with SHA-256 checksums.

The Mac binary isn't notarized, so macOS blocks it if you download it in a browser. Use the `curl` command above, or clear the block on the downloaded file:

```bash
xattr -d com.apple.quarantine ~/Downloads/workie-darwin-arm64
chmod +x ~/Downloads/workie-darwin-arm64
```

### Build from source

```bash
git clone https://github.com/agoodway/workie.git
cd workie
make install   # to ~/.local/bin; set PREFIX to change it
```

Building needs [Blood](https://github.com/anomalyco/blood) 0.0.22 and Clang 16+ (on macOS, the Xcode Command Line Tools). Intel Macs and Windows are not supported.

## Commands

### `workie begin [branch-name]`

Create a new worktree for isolated development.

```bash
workie begin feature/new-ui
```

Creates a worktree under `<repo>-worktrees/<branch>/`, copies configured files, and runs `post_create` hooks.

### `workie finish [branch-name]`

Remove a worktree.

```bash
workie finish feature/old-branch
workie finish feature/old-branch --prune-branch   # also delete the branch
workie finish feature/old-branch --force           # skip uncommitted changes check
```

### `workie setup [branch-name]`

Copy configured files and run `post_create` hooks on an **existing** worktree. Does not run `git worktree add` or create a branch. Use this when another tool (for example Codex) already created the worktree.

```bash
workie setup feature/foo --source-tree-path /repo --worktree-path /path/to/worktree
workie setup --source-tree-path /repo --worktree-path /path/to/worktree   # branch from checked-out branch
```

**Flags / env:**

| Input | Description |
|------|-------------|
| `--source-tree-path` | Source git repository (falls back to `CODEX_SOURCE_TREE_PATH`) |
| `--worktree-path` | Existing worktree directory (falls back to `CODEX_WORKTREE_PATH`) |

If no branch name is given, it is derived from the worktree's checked-out branch (detached HEAD is rejected). If given, `[branch-name]` must match that branch.

### `workie cleanup [branch-name]`

Run `pre_remove` hooks and a dirty-worktree check on an existing worktree. Does **not** run `git worktree remove` or delete branches.

```bash
workie cleanup feature/foo --source-tree-path /repo --worktree-path /path/to/worktree
workie cleanup feature/foo --source-tree-path /repo --worktree-path /path/to/worktree --force
```

**Flags / env:**

| Input | Description |
|------|-------------|
| `--source-tree-path` | Source git repository (falls back to `CODEX_SOURCE_TREE_PATH`) |
| `--worktree-path` | Existing worktree directory (falls back to `CODEX_WORKTREE_PATH`) |
| `--force` | Skip the uncommitted-changes check only (does not remove the worktree) |

If no branch name is given, it is derived from the worktree's checked-out branch (detached HEAD is rejected). If given, `[branch-name]` must match that branch.

### `workie init`

Generate a `.workie.yaml` configuration file with commented examples.

```bash
workie init
workie init --force              # overwrite existing
workie init --output custom.yaml # custom filename
```

### Root flags

```bash
workie --list       # list worktrees
workie --version    # version info
```

These flags also work with every command, such as `workie begin feature/new-ui --quiet`:

| Flag | Description |
|------|-------------|
| `-c`, `--config` | Custom config path |
| `-v`, `--verbose` | Verbose output |
| `-q`, `--quiet` | Quiet mode |

## Configuration

Place `.workie.yaml` in your repository root. Run `workie init` to generate a starter config.

```yaml
# Files/directories to copy into new worktrees
files_to_copy:
  - .env.example
  - scripts/
  - config/development.yaml

# Lifecycle hooks
hooks:
  post_create:
    - "npm install"
    - "make setup"
  pre_remove:
    - "npm run cleanup"
  timeout_minutes: 5
```

## How it works

1. Detects the repository root via `git rev-parse --show-toplevel`
2. Loads `.workie.yaml` from the repo root
3. Creates worktrees under `<repo>-worktrees/`
4. Copies configured files into the new worktree
5. Runs lifecycle hooks (`post_create` / `pre_remove`)

## License

MIT - see [LICENSE](LICENSE).
