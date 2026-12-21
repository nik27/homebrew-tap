# nik27/tap

A [Homebrew](https://brew.sh) tap for macOS and Linux.

```sh
brew install nik27/tap/hull
```

[Hull](https://github.com/nik27/hull) runs Claude Code on one task in your repository, sealed in containers, and hands back a branch that your own tests passed on. It needs Docker Engine 28 or later with buildx, which Homebrew does not install for you. Check the machine with `hull doctor`.

## Releasing

After a hull release is tagged:

```sh
bin/bump v0.5.0
```

This sets the formula's `url` and `sha256` and drops any `revision`. Open a pull request with the result and merge it once the install jobs pass on macOS and Linux.

A fix to the formula alone adds or raises `revision` below `license`. A fix to hull is a new hull release.
