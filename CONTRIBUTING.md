# Contributing to Workie

Thank you for your interest in contributing to Workie! We welcome contributions from the community and are excited to see what you'll bring to this Git worktree management CLI.

## Table of Contents

- [Getting Started](#getting-started)
- [Development Environment Setup](#development-environment-setup)
- [Code Style Guidelines](#code-style-guidelines)
- [Running Tests](#running-tests)
- [Pull Request Process](#pull-request-process)
- [Releasing](#releasing)
- [Issue Reporting Guidelines](#issue-reporting-guidelines)
- [Code of Conduct](#code-of-conduct)
- [Additional Resources](#additional-resources)

## Getting Started

Before you begin contributing, please:

1. Fork the repository on GitHub
2. Read through our [Code of Conduct](#code-of-conduct)
3. Check the [Issues](https://github.com/agoodway/workie/issues) page for open tasks
4. Set up your development environment following the instructions below

## Development Environment Setup

### Prerequisites

- **Blood 0.0.22** - [Install Blood](https://github.com/anomalyco/blood#get-started); `package.blood` pins the version
- **Clang 16+** - On macOS, the Xcode Command Line Tools
- **Git 2.5+** - Required for Git worktree functionality
- **Make** - For build automation (optional but recommended)

### Setup Steps

1. **Clone your fork:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/workie.git
   cd workie
   ```

2. **Add the upstream remote:**
   ```bash
   git remote add upstream https://github.com/agoodway/workie.git
   ```

3. **Install dependencies:**
   ```bash
   make deps
   # or manually:
   blood pkg fetch
   ```

4. **Verify your setup:**
   ```bash
   make build
   ./build/workie --version
   ```

5. **Run tests to ensure everything works:**
   ```bash
   make test
   ```

### Development Workflow

1. **Create a new branch for your feature:**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes** following our [code style guidelines](#code-style-guidelines)

3. **Test your changes:**
   ```bash
   make test
   make build
   ./build/workie --help  # Test the CLI
   ```

4. **Commit and push your changes:**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   git push origin feature/your-feature-name
   ```

### Available Make Commands

- `make help` - Show all available commands
- `make build` - Build the binary for your platform
- `make test` - Run all tests
- `make clean` - Clean build artifacts
- `make deps` - Download dependencies
- `make check` - Check types, ownership and lints
- `make install` - Install the binary to `~/.local/bin`
- `make version` - Show version information
- `make release-notes VERSION=v0.2.0` - Print that version's section of `CHANGELOG.md`

## Code Style Guidelines

Follow Blood's own guides, which the compiler prints offline: `blood guide style` and `blood guide naming`. Run `make check` before committing; it must report no lint findings.

### Project Structure

```
workie/
├── package.blood        # Manifest: dependencies and pinned Blood version
├── src/
│   ├── main.blood       # Command line and dispatch
│   ├── worktree.blood   # begin and --list
│   ├── finish.blood     # finish, and the checks it shares with cleanup
│   ├── linked.blood     # setup and cleanup
│   ├── init.blood       # init and the starter config
│   ├── config.blood     # Reading .workie.yaml
│   ├── files.blood      # Copying files into worktrees
│   ├── hooks.blood      # Running hooks
│   └── *_tests.blood    # Tests
└── openspec/            # Change proposals and specs
```

### Error Handling

- Fail with `Failure` and a message that tells the person what to do next
- Report a failed file copy or hook and carry on; it must not stop the command

## Running Tests

All contributions should include appropriate tests.

```bash
# Run all tests
make test

# Run the tests whose names contain a word
blood test -k finish
```

Most tests in `src/workie_tests.blood` run a whole command against a real Git repository in a temporary directory. Prefer that over testing a helper, and check what the command did to the files and to Git.

## Pull Request Process

### Before Submitting

1. **Sync with upstream:**
   ```bash
   git fetch upstream
   git checkout main
   git merge upstream/main
   ```

2. **Rebase your branch:**
   ```bash
   git checkout your-feature-branch
   git rebase main
   ```

3. **Run the full test suite:**
   ```bash
   make test
   make build
   ```

4. **Check and lint your code:**
   ```bash
   make check
   ```

### PR Requirements

- ✅ **Tests pass** - All existing and new tests must pass
- ✅ **Checks pass** - Run `make check`
- ✅ **Documentation updated** - Update README.md if needed, and add changes users will notice under `Unreleased` in CHANGELOG.md
- ✅ **Tests included** - New features must include tests
- ✅ **Commit messages** - Use conventional commit format
- ✅ **No breaking changes** - Unless discussed in an issue first

### Commit Message Format

We use [Conventional Commits](https://www.conventionalcommits.org/) format:

```
type(scope): description

[optional body]

[optional footer]
```

**Types:**
- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `test:` Adding or updating tests
- `refactor:` Code refactoring
- `style:` Code style changes
- `chore:` Build process or auxiliary tool changes

**Examples:**
```
feat(manager): add support for nested worktree directories

fix(config): handle missing configuration files gracefully

docs: update installation instructions

test(config): add tests for YAML parsing edge cases
```

### PR Template

When creating a PR, please include:

1. **What changed** - Brief description of the changes
2. **Why** - Explain the motivation for the changes
3. **How to test** - Steps to test the changes
4. **Screenshots** - If applicable, for UI changes
5. **Related issues** - Link to related issues using `Closes #123`

### Review Process

1. **Automated checks** - CI will run tests and linting
2. **Code review** - At least one maintainer will review
3. **Address feedback** - Make requested changes
4. **Final approval** - Maintainer approves and merges

## Releasing

Pushing a version tag publishes a public release, with that version's section of `CHANGELOG.md` as its notes. For version 0.3.0:

1. In `CHANGELOG.md`, add a `## 0.3.0 - YYYY-MM-DD` heading below `## Unreleased`, so the unreleased changes fall under it.
2. Set the version in `package.blood` and `src/version.blood`.
3. Preview the notes with `make release-notes VERSION=v0.3.0`.
4. Commit, push to `main` and wait for CI to pass.
5. Tag that commit and push the tag:
   ```bash
   git tag -a v0.3.0 -m v0.3.0
   git push origin v0.3.0
   ```

The workflow publishes nothing if a test or build fails, or if the changelog has no notes for the tag.

## Issue Reporting Guidelines

When reporting issues, please help us help you by providing detailed information.

### Before Reporting

1. **Search existing issues** - Your issue might already be reported
2. **Update to latest version** - Check if the issue persists in the latest release
3. **Try minimal reproduction** - Isolate the problem as much as possible

### Issue Template

Please include the following information:

#### Bug Reports

```markdown
## Bug Description
A clear and concise description of what the bug is.

## Steps to Reproduce
1. Go to '...'
2. Click on '....'
3. Scroll down to '....'
4. See error

## Expected Behavior
What you expected to happen.

## Actual Behavior
What actually happened.

## Environment
- OS: [e.g. macOS 15.0, Ubuntu 22.04]
- Workie version: [e.g. 1.0.0]
- Git version: [e.g. 2.39.0]

## Additional Context
Add any other context about the problem here.
- Configuration files
- Command output
- Error messages
- Screenshots
```

#### Feature Requests

```markdown
## Feature Description
A clear and concise description of what you want to happen.

## Problem Statement
Explain the problem you're trying to solve.

## Proposed Solution
Describe your proposed solution.

## Alternatives Considered
Any alternative solutions or features you've considered.

## Additional Context
Add any other context or screenshots about the feature request.
```

### Issue Labels

We use labels to categorize issues:

- `bug` - Something isn't working
- `enhancement` - New feature or request
- `documentation` - Improvements or additions to documentation
- `good first issue` - Good for newcomers
- `help wanted` - Extra attention is needed
- `question` - Further information is requested

## Code of Conduct

We are committed to providing a welcoming and inspiring community for all. Please read and follow our Code of Conduct.

### Our Pledge

We pledge to make participation in our project and community a harassment-free experience for everyone, regardless of:

- Age, body size, visible or invisible disability
- Ethnicity, sex characteristics, gender identity and expression
- Level of experience, education, socio-economic status
- Nationality, personal appearance, race, religion
- Sexual identity and orientation

### Our Standards

**Positive behavior includes:**
- Using welcoming and inclusive language
- Being respectful of differing viewpoints and experiences
- Gracefully accepting constructive criticism
- Focusing on what is best for the community
- Showing empathy towards other community members

**Unacceptable behavior includes:**
- The use of sexualized language or imagery
- Trolling, insulting/derogatory comments, and personal or political attacks
- Public or private harassment
- Publishing others' private information without explicit permission
- Other conduct which could reasonably be considered inappropriate

### Enforcement

Project maintainers are responsible for clarifying standards of acceptable behavior and will take appropriate and fair corrective action in response to any instances of unacceptable behavior.

Report any incidents to the project maintainers. All complaints will be reviewed and investigated promptly and fairly.

## Additional Resources

### Learning Resources

- [Blood Guide](https://github.com/anomalyco/blood/blob/dev/docs/guide/README.md)
- [Git Worktree Documentation](https://git-scm.com/docs/git-worktree)
- [YAML Specification](https://yaml.org/spec/)

### Development Tools

- **Editor support:** `blood lsp` starts the language server
- **Coding agents:** Blood has [instructions for agents](https://github.com/anomalyco/blood/blob/dev/skills/blood/SKILL.md)

### Communication

- **Issues:** Use GitHub Issues for bug reports and feature requests
- **Discussions:** Use GitHub Discussions for questions and community chat
- **Security:** Report security issues privately to maintainers

### Getting Help

If you need help contributing:

1. Check the [documentation](./README.md) and [usage guide](./USAGE.md)
2. Look for `good first issue` labeled issues
3. Ask questions in GitHub Discussions
4. Reach out to maintainers if you're stuck

Thank you for contributing to Workie! 🚀

---

*This contributing guide is inspired by best practices from the open-source community and is designed to help you contribute effectively to the project.*
