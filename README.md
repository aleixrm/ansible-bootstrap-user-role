# ansible-bootstrap-user-role

Role for adding the Ansible user to the target machine and configuring SSH public keys supplied through a role variable.

## Requirements

On the control node:

- Ansible Core 2.15 or later (the declared minimum; 2.15 has not been tested).
- The `ansible.posix` collection, version `>=1.5.0,<2.2.0`. It is not included
  in `ansible-core`, though it may already be included in the full `ansible`
  package. The upper bound allows use with Ansible Core 2.15; newer collection
  versions may require a newer Ansible Core.

On the managed node, the role requires Python compatible with Ansible, Bash,
OpenSSH server (`sshd`) with a working service, and `sudo` (including `visudo`).
Run the role with privileges to manage users, system files, and the SSH service.
The role does not install these prerequisites.

## Variables

| Variable | Default value | Description |
| --- | --- | --- |
| `bootstrap_ansible_user_name` | `ansible` | Name of the user to create. |
| `bootstrap_ansible_user_authorized_keys` | `[]` | List of authorized SSH public keys. |
| `bootstrap_ansible_user_sshd_service` | `ssh` | Name of the SSH daemon service to restart. |

## How to use the role

Create a file named `requirements.yaml` in your project and add the role and its
collection dependency:
```yaml
# requirements.yaml
---
roles:
  - name: bootstrap_ansible_user
    src: git@github.com:aleixrm/ansible-bootstrap-user-role.git
    version: v0.0.1

collections:
  - name: ansible.posix
    version: ">=1.5.0,<2.2.0"
```

Install both the role and the collection with `ansible-galaxy install -r
requirements.yaml`. Installing the standalone role alone does not automatically
install its collection dependency. When using a checkout of this repository, its
collection dependencies can instead be installed with `ansible-galaxy
collection install -r requirements.yaml` from the repository root.

Variables can be overridden from the playbook:

```yaml
roles:
  - role: bootstrap_ansible_user
    vars:
      bootstrap_ansible_user_name: deploy
      bootstrap_ansible_user_authorized_keys:
        - ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... operator@example
        - ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABA... backup@example
      bootstrap_ansible_user_sshd_service: sshd
```

## Testing

The Molecule scenario runs the role in disposable Debian and Fedora containers,
checks its configuration, and verifies idempotence. The scenario and its
dependencies are independent of the role itself.

### Local tests

Install Make and rootless Podman on Linux. The host must support rootless user
namespaces, have subordinate UID and GID ranges configured for the current
user, and expose a usable `/dev/fuse`. Network access is needed to download
the images, Python packages, Ansible collections, and Debian packages. Run
`make test` from a writable checkout; `make lint` runs ansible-lint instead.
Python, uv, Ansible, and Molecule run only in the development image, not on the
host. Direct Python dependencies are pinned; transitive dependencies are not
locked.

The development container runs as a non-root user without `--privileged` and
uses its own rootless Podman to create the test containers. It does not
mount the host Podman socket. The nested container shares the development
container's network namespace, not the host network namespace. The outer
container disables SELinux labeling to permit the nested storage and checkout
mounts; this reduces SELinux isolation for that container.

Use `make deps` to install both sets of Ansible collections, or `make shell`
for an interactive shell inside the development container. The
collections and caches are stored in the ignored `.ansible` and `.cache`
directories in the checkout. The named Podman volume stores nested images and
containers between runs. `make clean` removes that entire volume and the
development image; it does not remove the checkout's collections or caches.
Avoid concurrent runs using the same volume: the scenario uses a fixed container
name. `DEV_IMAGE` and `DEV_STORAGE` can be overridden to use different names.

The GitHub Actions workflow runs the same container-based test on pushes and
pull requests. Its runner must also support rootless nested Podman and expose
`/dev/fuse`.

## License

This project is licensed under the [MIT License](LICENSE).
