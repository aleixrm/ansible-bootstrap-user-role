# Changelog

All notable changes to this project are documented in this file.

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
