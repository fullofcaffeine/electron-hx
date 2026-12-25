# Security policy

## Report a vulnerability

Do not open a public issue for a vulnerability. Use the private report form of
GitHub: open the
[Security tab](https://github.com/fullofcaffeine/electron-hx/security) of this
repository and select **Report a vulnerability**.

Say which version you use, what an attacker can do, and how to reproduce the
problem. Do not include real passwords, tokens, or personal data.

Examples of a vulnerability in this library:

- a way to bypass the closed preload bridge or to reach `ipcRenderer` from a page;
- a type that presents an untrusted native message as a trusted value; or
- a secret in the repository or its history.

Report a problem in Electron itself to that project.

## Supported versions

Only the latest release gets security fixes. The library is before version 1.0,
and there is no fixed response time.
