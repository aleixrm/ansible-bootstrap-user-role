# Contributing

Thank you for considering a contribution to this project.

## Pull request policy

All changes must be submitted through a pull request from a fork.

- External contributors must create a personal fork of this repository.
- Create a focused branch in your fork, based on the latest `main` branch.
- Push commits to your fork and open a pull request targeting `main` in this repository.
- Do not push commits directly to `main` in this repository.
- Do not open pull requests that include private credentials, private SSH keys, or unrelated changes.
- Do not merge the pull request until all required CI checks pass.
- Pull requests affecting SSH, sudo, privilege escalation, or account management require additional security review.

Maintainers may return changes for revision or close pull requests that do not meet the project's contribution, testing, or security requirements.

## Development environment

Use the provided Make targets inside the repository's development container:

- `make deps` installs role and Molecule dependencies.
- `make lint` runs `ansible-lint`.
- `make test` runs the Molecule scenario.
- `make shell` opens an interactive development shell.

Host requirements are Linux with rootless Podman, `/dev/fuse`, and configured subordinate UID/GID ranges.

## Making changes

- Fork the repository and create a focused branch.
- Preserve compatibility with Ansible Core 2.15 and later.
- Add or update Molecule coverage for functional changes.
- Update the README and argument specifications for user-visible changes.
- Use documentation in English.
- Avoid adding personal information, credentials, private keys, or secrets to examples and tests.

## Pull request title and commit format

Pull request titles must follow Conventional Commits. CI validates the title
when a pull request is opened, edited, reopened, or updated:

- `fix:` for bug fixes
- `feat:` for backward-compatible features
- `perf:` for performance improvements
- `refactor:` for code changes that are neither fixes nor features
- `docs:` for documentation changes
- `test:` for tests
- `ci:` for CI changes
- `chore:` for maintenance

An optional scope is supported, for example `fix(ssh): validate service`.
Use `feat!:`, `fix!:`, or another type with `!` in the title for breaking
changes. Individual commits within a pull request are not checked.

Maintainers should use squash merge and verify that the final commit message
matches the pull request title. GitHub allows the message to be edited during
merge, so title validation alone cannot enforce the final commit message.
Include any additional breaking-change details in the commit body.

## Validation

Before submitting a pull request, run:

```shell
make lint
make test
```

Pull requests should explain security implications when they affect SSH, sudo, privilege escalation, or account management.
