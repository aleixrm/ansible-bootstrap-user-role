# Security Policy

## Supported versions

Security fixes are provided for the latest published release. Users should upgrade to the newest release rather than relying on older tags.

## Reporting a vulnerability

Please do not open a public GitHub issue for a suspected security vulnerability.

Report vulnerabilities privately by emailing:

- aleixrm-dev@proton.me

Include:

- A description of the issue and affected versions.
- Reproduction steps or a minimal example.
- Potential impact, especially if it concerns SSH access or privilege escalation.
- Any suggested remediation, if available.

Please allow a reasonable period for investigation and a fix before public disclosure.

## Security-sensitive behavior

This role can:

- Modify `/etc/ssh/sshd_config`.
- Remove SSH public keys not present in the configured key list.
- Lock the target user's password.
- Create a passwordless sudo rule granting the user all commands as root.

Operators should test changes on disposable hosts, maintain an alternate recovery path, and use only reviewed SSH public keys.
