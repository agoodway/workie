# Changelog

What changed in each release, for people who use Workie. The release workflow publishes a version's section as its GitHub release notes. Versions follow [Semantic Versioning](https://semver.org/).

## Unreleased

## 0.2.0 - 2026-12-24

This is the first published release of Workie, a command-line tool for managing Git worktrees. The [README](https://github.com/agoodway/workie#readme) covers installation and commands.

The changes below affect you if you built an earlier version from source.

### Changed

- Workie is now written in [Blood](https://github.com/anomalyco/blood) instead of Go. Building from source needs Blood 0.0.22 and Clang 16+.
- Shell completions come from `workie --completions bash|zsh|fish`.
- `workie help <command>` is now `workie <command> --help`.
- Copied files keep their permissions.
- A hook whose command doesn't exist reports exit code 127.

### Removed

- Intel Mac and Windows support.
- The AI, issue provider, `watch`, autopilot and `setup-sprite` features from earlier development versions.
