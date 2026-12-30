# Homebrew tap

```console
brew install liam-g/tap/noirspect
```

| Formula | Description |
|---|---|
| [noirspect](https://github.com/Liam-G/noirspect) | Static analyzer for under-constrained values in Noir zero-knowledge circuits. macOS (Apple silicon) and Linux (x86_64, arm64). |

The formula installs the prebuilt binary of a GitHub release and checks its SHA-256.
Every change is installed and tested on all three platforms.

After a noirspect release, `scripts/update-noirspect.sh` compares the published checksums
with the downloaded files and rewrites the formula.
