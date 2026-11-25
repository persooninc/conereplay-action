# Security

## Reporting a vulnerability

Do not file public GitHub issues for security vulnerabilities.

Email a detailed report to **r@persooninc.com**. This is the same reporting address published in the ConeReplay package's own `SECURITY.md`. Please include:

- The affected action ref (tag or commit SHA)
- The smallest workflow or input that reproduces it
- The impact you expect

We aim to acknowledge within 72 hours, matching the ConeReplay package policy.

## Scope

This is a composite action that installs a pinned `conereplay` from PyPI and, when `comment` is true, uses `github-token` to post one pull request comment through the GitHub API. Grant only `contents: read` and `pull-requests: write`.
