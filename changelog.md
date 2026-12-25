# Changelog

All notable changes to this project are documented in this file.

## [0.1.0](https://github.com/aleixrm/ansible-bootstrap-user-role/compare/v0.0.1...v0.1.0) (2026-12-25)


### Added

* security improvements and docs ([888e3ef](https://github.com/aleixrm/ansible-bootstrap-user-role/commit/888e3efe605c8b014312ae0c64430cdfb46b8601))


### CI

* adds ansible galaxy-publish ([ccd0136](https://github.com/aleixrm/ansible-bootstrap-user-role/commit/ccd01364aca2b8d881476d6eaad078d58b2e054e))
* adds templates and improves process ([88f2feb](https://github.com/aleixrm/ansible-bootstrap-user-role/commit/88f2febff163121d5cf4f3c9ffbea974b14a491f))
* configures releases ([a39fc0e](https://github.com/aleixrm/ansible-bootstrap-user-role/commit/a39fc0e8df300b98b8eb3bb518e495caf3c0ac24))
* corrects molecule workflow ([04c7325](https://github.com/aleixrm/ansible-bootstrap-user-role/commit/04c7325046c69d60222f01dd6d83b5e2fb5737d2))

## [v0.0.1] - 2026-12-25

### Added

- Initial role for creating and configuring a dedicated Ansible SSH user.
- Support for custom usernames and SSH daemon service names.
- Exclusive management of the user's authorized SSH public keys.
- Locked account passwords and per-user SSH password authentication restrictions.
- Passwordless sudo configuration in `/etc/sudoers.d`.
- Argument specifications for all role variables.
- MIT license.
- Molecule tests for Debian 13 and Fedora 45.
- Container-based local test workflow using Make and rootless Podman.
- GitHub Actions workflow for running Molecule tests on pushes and pull requests.

### Changed

- Added validation of SSH configuration with `sshd -t` before applying changes.
- Added validation of sudo configuration with `visudo` before installing it.
- Updated project documentation for installation, configuration, requirements, and testing.
