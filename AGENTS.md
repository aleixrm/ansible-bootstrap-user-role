# Repository Agent Instructions

## Project overview

This repository contains an Ansible role that creates a dedicated SSH key-only user for Ansible automation. It manages account settings, authorized SSH keys, `sshd` configuration, passwordless sudo, and service restarts.

## Working conventions

- Keep project documentation in English.
- Reply to the user in Spanish.
- Use Ansible fully qualified collection names (FQCN), for example `ansible.builtin.copy`.
- Preserve compatibility with Ansible Core 2.15 and later.
- Use lowercase snake_case role variables. Add new public variables to `defaults/main.yaml` and `meta/argument_specs.yaml`.
- Use `---` at the start of YAML files where that convention is already established.
- Prefer focused changes and preserve existing behavior unless the request changes it.
- Do not modify or create private credentials, SSH private keys, or secrets. Public test keys may be used only as synthetic fixtures.

## Security-sensitive changes

Changes involving SSH, sudo, privilege escalation, account management, file permissions, or configuration validation require careful review.

- Validate `sshd_config` before installing changes.
- Validate sudoers files with `visudo`.
- Preserve secure ownership and modes for `.ssh`, `authorized_keys`, and sudoers files.
- Prefer explicit assertions for user-controlled values and safe names or service names.
- Do not weaken authentication or sudo restrictions without an explicit requirement.
- Update the Molecule verifier when security behavior changes.

## Documentation

When a public variable or user-visible role behavior changes:

- Update `README.md`.
- Update `defaults/main.yaml`.
- Update `meta/argument_specs.yaml`.
- Update relevant Molecule coverage.
- Keep examples generic and free of personal information or real credentials.

Do not edit release metadata or generated changelog content unless the task explicitly asks for it.

## Validation

Use the repository's containerized Make targets from the repository root:

```shell
make lint
make test
```

Use `make deps` only when dependencies need to be installed. Do not report validation as successful unless it has actually completed successfully.

For focused YAML or task changes, inspect the affected files and run the narrowest relevant validation first. Final validation should normally include `make lint`; functional changes should normally include `make test`.

## Pull requests and commits

Use Conventional Commit-style pull request titles. CI validates these types:

- `fix:` for bug fixes
- `feat:` for backward-compatible features
- `perf:` for performance improvements
- `refactor:` for code changes that are neither fixes nor features
- `docs:` for documentation changes
- `test:` for test coverage
- `ci:` for CI changes
- `chore:` for maintenance

An optional scope is supported, for example `fix(ssh): validate service`.
Use `!` in the title for breaking changes, for example `feat!:` or `fix!:`.
Individual commits within a pull request are not checked by this CI validation.

Use squash merge and verify that the final commit message matches the pull
request title. Include additional breaking-change details in the commit body.
See `CONTRIBUTING.md` for the pull request policy.
