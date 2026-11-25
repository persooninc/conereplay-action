# Example fixtures

- `traces/` holds three sanitized refund-workflow JSON traces (`refund-order-a.json`, `-b`, `-c`).
- `jsonl/refund-order-a.jsonl` is the first trace as one JSON object per line, the format `conereplay.Recorder` writes.
- `modify.json` is the proposed change. It substitutes the refund policy output, changing the policy from 30 days to 5 days.

## Replay them

From the repository root, with `conereplay==0.1.2` installed (see CONTRIBUTING.md):

```bash
conereplay corpus --traces example/traces --modify example/modify.json --report /tmp/report.md --format markdown
```

As an action step, with the threshold gate disabled:

```yaml
- uses: persooninc/conereplay-action@v1
  with:
    traces: example/traces
    modify: example/modify.json
    fail-on: never
```

On these fixtures the outcome-change rate is 100.0%, so `fail-on: never` is what keeps the job green. The same commands are exercised by `tests/test_run.sh` (the real-package directory case) and `tests/test_docs.sh`.
