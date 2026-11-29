# Contributing

Run the full test suite before opening a change:

```bash
python3 -m venv .venv
.venv/bin/pip install 'conereplay==0.1.2'
PATH=".venv/bin:$PATH" bash tests/run_all.sh
```

`tests/run_all.sh` must exit 0. It needs `bash` and `jq`.

Inputs, outputs, and permissions are described in [README.md](README.md). Optional lint gates (actionlint, shellcheck, gitleaks) and their commands are listed there too.

CI (the `self-test` workflow) runs on the self-hosted `[self-hosted, dev-home-01]` runner group. The custom `dev-home-01` label is declared in `.github/actionlint.yaml` so `actionlint` accepts it.

To report a security issue, follow [SECURITY.md](SECURITY.md) and do not open a public issue.
