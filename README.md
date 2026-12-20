# ansible-bootstrap-user-role

Role for adding the Ansible user to the target machine and configuring SSH public keys supplied through a role variable.

## Variables

| Variable | Default value | Description |
| --- | --- | --- |
| `bootstrap_ansible_user_name` | `ansible` | Name of the user to create. |
| `bootstrap_ansible_user_authorized_keys` | `[]` | List of authorized SSH public keys. |
| `bootstrap_ansible_user_sshd_service` | `ssh` | Name of the SSH daemon service to restart. |

## How to use the role

Create a file named `requirements.yaml` in your project and add the role:
```yaml
# requirements.yml
---
roles:
  - name: bootstrap_ansible_user
    src: git@github.com:aleixrm/ansible-bootstrap-user-role.git
    version: v1.0.0
```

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

  ## License

  This project is licensed under the [MIT License](LICENSE).
