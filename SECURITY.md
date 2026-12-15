# Security policy

## Reporting a problem

Report it privately with GitHub's private vulnerability reporting: open the **Security** tab of the repository and
choose **Report a vulnerability**
(<https://github.com/dcosta500/pt_lean/security/advisories/new>). Do not open a public issue or PR for it.

## What is in scope

- The CI and the workflows in `.github/workflows/`, including how they treat PRs from forks.
- The scripts in `tools/`, including `tools/ci_check.py`.
- Secrets and tokens: any way to read or leak them.
- Anything that runs code when a Lean module is compiled, such as `#eval`, `run_cmd`, `initialize` or `import Lean`.

## What is not

A mistake in the law as formalized here is not a security problem. If a number, a deadline or a reading is wrong, open
a `correção` (correction) or `achado` (finding) issue with the form.
