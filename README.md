# Shadow

Shadow runs your project's heavy commands (`node`, `npm`, `python`, `pytest`, ...) on a
Linux server while they look local: same paths, same output, `localhost:3000` still works.
Files sync both ways. `git`, `gh`, `claude` and your credentials stay on your Mac.

This repository holds the install bundle only. It is private: you need to be invited to it
and be logged in with the GitHub CLI (`gh auth login`).

## Install (macOS, Apple Silicon or Intel)

```sh
cd ~/Downloads
gh release download --repo raiharsh88/shadow-releases --pattern '*-macos.tar.gz' --clobber
shasum -a 256 shadow-*-macos.tar.gz     # compare with the SHA-256 below
tar -xzf shadow-*-macos.tar.gz
sh shadow-*-macos/install.sh
```

Current build: `8565711`
SHA-256 of `shadow-8565711-macos.tar.gz`: `ee811a98bc38db1d4de0414dfe9f7c91023a0d913998b34f4b444fdf5565dd9a`

Use the install script; do not drag the binary somewhere by hand (macOS would block it).
Running the script again upgrades in place. To remove: `sh shadow-*-macos/install.sh --uninstall`.

## Start

```sh
shadow login          # paste the key you were given
cd your-project
shadow up
```

The first `shadow up` asks once whether to route your shell and Claude Code through Shadow.
Answer `n` to leave your shell start-up files untouched; `shadow hook uninstall` undoes a yes.

Full guide: [QUICKSTART.md](QUICKSTART.md).
