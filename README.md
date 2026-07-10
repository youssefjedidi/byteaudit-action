# ByteAudit Passport Guard

This public wrapper installs a checksum-pinned proprietary ByteAudit engine and
runs it locally on an Ubuntu x86-64 GitHub Actions runner. Source code is not
uploaded to ByteAudit, and the engine does not use network-backed analyzers
unless `allow-network-audit` is explicitly enabled.

Pin this action to a full commit SHA:

```yaml
permissions:
  contents: read

jobs:
  byteaudit-passport:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683
        with:
          fetch-depth: 0
      - uses: youssefjedidi/byteaudit-action@<full-commit-sha>
        with:
          gate: team-pr
          enforcement: observe
```

`observe` reports without failing passport decisions. After calibration,
`guard` fails blocks and `strict` fails warnings and blocks. Internal engine,
download, or checksum failures always fail.

Reports are written under `RUNNER_TEMP`, summarized in the job summary, and
uploaded for 14 days by default. They may contain local paths or short source
snippets and inherit the repository's artifact access controls.
