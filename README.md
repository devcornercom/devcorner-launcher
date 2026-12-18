# devcorner

The devcorner program for macOS and Linux, on Arm and Intel: it signs a machine in to [devcorner](https://devcorner.devcorner.workers.dev) and opens Claude Code, Codex or OpenCode connected to it. Each release here holds the program for each platform, `install.sh`, `SHA256SUMS` and a signed `manifest.json`.

## Install

```sh
curl -fsSL https://devcorner.devcorner.workers.dev/install.sh | sh
```

It installs `~/.local/bin/devcorner`, with no sudo, after checking the download against the release's `SHA256SUMS`, and at a terminal goes on to set the machine up (`devcorner setup`): one code to approve signs it in, and its background service starts. Running `devcorner setup` again changes nothing already set up.

Install with that line. On macOS a program downloaded in a browser is marked as from the internet, and macOS stops it at once (killed, exit 137): before running a file you downloaded that way, remove the mark with `xattr -d com.apple.quarantine <file>`.

## Update

`devcorner update` installs the newest release in place. It checks the release's `manifest.json` against the release key the program carries, an Ed25519 key, and each file against the manifest, and refuses a release that is not signed by it, or a file that is not the one it names.

## Licence

MIT: see [LICENSE](LICENSE). Releases: https://github.com/devcornercom/devcorner-launcher/releases.
