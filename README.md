# ansible-bootstrap-user-role

An Ansible role that creates a dedicated SSH key-only user for Ansible on target hosts. It
configures the user's shell and home directory, installs an exclusive set of
public keys, disables password authentication for that user, grants passwordless
sudo access, and restarts `sshd` when the SSH configuration changes.

## Requirements

On the control node:

- Ansible Core 2.15 or later.
- The `ansible.posix` collection, version `>=2.2.2,<3.0.0`. It is not included
  in `ansible-core`, although it may be included in the full `ansible` package.

On each managed node:

- Python with a version supported by Ansible.
- Bash.
- OpenSSH server (`sshd`) and a working service.
- `sudo`, including `visudo`.
- Privileges sufficient to create users, write system configuration, manage
  `/etc/sudoers.d`, and restart the SSH service.

The role does not install these prerequisites.

## Variables

| Variable | Default value | Description |
| --- | --- | --- |
| `bootstrap_ansible_user_name` | `ansible` | Name of the user to create. The role uses `/home/<name>` and creates a Bash login environment. |
| `bootstrap_ansible_user_authorized_keys` | `[]` | Required non-empty list of SSH public keys. The role manages `authorized_keys` exclusively and removes keys that are not in this list. |
| `bootstrap_ansible_user_sshd_service` | `ssh` | Name of the SSH daemon service to restart after configuration changes. Use `sshd` on Fedora or RHEL-like hosts. |

## What the role configures

The role is intended for bootstrap accounts, but it does not perform initial
SSH key provisioning itself. Provide at least one key through
`bootstrap_ansible_user_authorized_keys` before relying on SSH access.

For the selected user, the role:

- Creates or updates the account with a locked password and `/bin/bash` as its
  shell.
- Creates `/home/<name>/` and `/home/<name>/.ssh/` with secure ownership and
  permissions.
- Writes `/home/<name>/.ssh/authorized_keys` with the keys supplied in the
  variable. This is an exclusive key set.
- Adds an SSH `Match User` block that sets `PasswordAuthentication no` and
  `PubkeyAuthentication yes`.
- Validates `sshd_config` with `sshd -t` before writing the change and restarts
  the configured SSH service only after a change.
- Creates `/etc/sudoers.d/90-<name>` allowing that user to run all commands as
  root without a password. The file is validated with `visudo`.

## How to use the role

### 1. Install the role and collection

You can install the published role from Ansible Galaxy:

```shell
ansible-galaxy role install aleixrm.bootstrap_ansible_user
ansible-galaxy collection install ansible.posix:>=2.2.2,<3.0.0
```

For reproducible project dependencies, create a `requirements.yaml` file:

```yaml
---
roles:
  - name: aleixrm.bootstrap_ansible_user
    src: aleixrm.bootstrap_ansible_user
    version: "<release-version>" # For example: "0.1.0" or ">=0.1.0"

collections:
  - name: ansible.posix
    version: ">=2.2.2,<3.0.0"
```

Install both dependencies with:

```shell
ansible-galaxy install -r requirements.yaml
```

To use a Git checkout instead of Ansible Galaxy, add the role repository to the
same file:

```yaml
---
roles:
  - name: bootstrap_ansible_user
    src: git@github.com:aleixrm/ansible-bootstrap-user-role.git
    version: "<release-tag>" # For example: "v0.1.0"

collections:
  - name: ansible.posix
    version: ">=2.2.2,<3.0.0"
```

### 2. Configure the bootstrap user

Pass the existing SSH public keys directly as a list in the play or in inventory.
Use the complete public key text, including the key type and comment:

```yaml
bootstrap_ansible_user_name: deploy
bootstrap_ansible_user_authorized_keys:
  - "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... operator@example"
bootstrap_ansible_user_sshd_service: ssh
```

Then add the role to a playbook:

```yaml
---
- name: Bootstrap an Ansible account
  hosts: managed_nodes
  become: true

  roles:
    - role: aleixrm.bootstrap_ansible_user
      vars:
        bootstrap_ansible_user_name: deploy
        bootstrap_ansible_user_authorized_keys:
          - "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... operator@example"
        bootstrap_ansible_user_sshd_service: ssh
```

Use `sshd` for Fedora and RHEL-like systems instead:

```yaml
bootstrap_ansible_user_sshd_service: sshd
```

When using a local Git checkout as `bootstrap_ansible_user`, replace the role
name in the playbook with `bootstrap_ansible_user`.

For an inventory containing one or more target hosts:

```yaml
managed_nodes:
  hosts:
    server1.example.com:
    server2.example.com:
      ansible_host: 192.0.2.20
```

The play normally needs an initial login account that is allowed to use `sudo`:

```shell
ansible-playbook -i inventory/hosts.yml bootstrap.yml --ask-become-pass
```

If the initial SSH user differs from the local username, pass it explicitly:

```shell
ansible-playbook -i inventory/hosts.yml bootstrap.yml \
  -u initial_admin --ask-pass --ask-become-pass
```

After the role succeeds, connect as the new account with the same existing key.
If the private key is loaded in your SSH agent or configured in `~/.ssh/config`,
no additional Ansible key option is needed:

```shell
ansible managed_nodes -i inventory/hosts.yml -m ping -u deploy
```

If the key is not loaded in the agent, specify its private key path explicitly:

```shell
ansible managed_nodes -i inventory/hosts.yml -m ping \
  -u deploy --private-key ~/.ssh/id_ed25519
```

You can store the same account and key settings in inventory variables:

```yaml
# inventory/host_vars/server1.example.com.yml
ansible_user: deploy
# Optional if the key is not already handled by SSH agent or ~/.ssh/config.
ansible_private_key_file: ~/.ssh/id_ed25519
```

## Testing

The Molecule scenario runs the role in disposable Debian 13 and Fedora 45
containers, verifies account and SSH configuration, passwordless sudo, and
idempotence, and then destroys the containers.

### Local tests

Install Make and rootless Podman on Linux. The host must support rootless user
namespaces, have subordinate UID and GID ranges configured for the current
user, and expose a usable `/dev/fuse`. Network access is needed to download
images, Python packages, Ansible collections, and system packages.

Run `make test` from a writable checkout. `make lint` runs `ansible-lint` instead,
and `make deps` installs both the role's collection and the Molecule collection.
`make shell` opens an interactive shell in the development container.

The development container runs as `podman` without `--privileged` and starts a
nested rootless Podman instance. It does not mount the host Podman socket, and
the test containers share the development container's network namespace rather
than the host namespace. The outer container disables SELinux labeling to permit
nested storage and checkout mounts; this reduces SELinux isolation for that
container.

Python, uv, Ansible, and Molecule run inside the development image, not on the
host. Dependencies and caches are stored in the ignored `.ansible` and `.cache`
directories in the checkout. The named Podman volume stores nested images and
containers between runs. `make clean` removes that volume and the development
image, but does not remove the checkout's collections or caches.

Avoid concurrent runs with the same storage volume because the scenario uses
fixed container names. `DEV_IMAGE` and `DEV_STORAGE` can be overridden to use
different names.

The GitHub Actions workflow runs linting and the container-based Molecule test for pushes and pull requests. Its runner must support rootless nested Podman and expose `/dev/fuse`.

## Releases

Releases are automated with [Release Please](https://github.com/googleapis/release-please).
Commits merged into `main` determine the next Semantic Version according to
[Conventional Commits](https://www.conventionalcommits.org/):

| Commit prefix | Release impact |
| --- | --- |
| `fix:` | Patch: `0.0.1` to `0.0.2` |
| `feat:` | Minor: `0.0.1` to `0.1.0` |
| `feat!:`, `fix!:`, or a `BREAKING CHANGE:` footer | Major: `0.0.1` to `1.0.0` |

Release Please opens or updates a release pull request and updates
`changelog.md`. Merging that pull request creates the version tag and GitHub
Release automatically.

Example commits:

```text
fix: validate the SSH service before restart
feat: support custom sudoers directory
feat!: rename bootstrap_ansible_user_name
```

### Publishing to Ansible Galaxy

The same workflow then imports the role into Ansible
Galaxy, including its version tags.

If the Galaxy import fails after the GitHub release is created, rerunning the
workflow may not retry the import because the release already exists. Retry it
manually using Ansible and a Galaxy API token:

```shell
ansible-galaxy role import --api-key "$GALAXY_API_KEY" --branch main \
  --role-name bootstrap_ansible_user aleixrm ansible-bootstrap-user-role
```

After the role has been imported, it can also be installed from Galaxy as
`aleixrm.bootstrap_ansible_user`.

## Security considerations

This role makes privileged and potentially access-disrupting changes:

- `bootstrap_ansible_user_authorized_keys` is managed exclusively. Keys not in
  the list are removed from the selected user's `authorized_keys` file.
- The role creates a sudoers rule that grants the selected user
  `NOPASSWD:ALL`.
- It modifies `/etc/ssh/sshd_config` with a per-user `Match User` block and
  restarts the configured SSH service after a change.
- The role rejects an empty key list. Always maintain an alternate recovery or
  console path before applying it to an important host.

Test the role on a disposable host first. The role validates `sshd_config` and
the sudoers file before installing them, but it cannot guarantee that the
configured key is valid or that a separate SSH access path remains available.

## Community

Contributions are governed by [`CONTRIBUTING.md`](CONTRIBUTING.md) and the
[`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md). Report suspected vulnerabilities
through [`SECURITY.md`](SECURITY.md), not through public issues.

## License

This project is licensed under the [MIT License](LICENSE).
