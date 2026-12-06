# Shadow

Shadow runs your project's heavy commands (`node`, `npm`, `python`, `pytest`, ...) on a
Linux server while they look local: same paths, same output, `localhost:3000` still works.
Files sync both ways. `git`, `gh`, `claude` and your credentials stay on your Mac.

This repository holds the install bundle only. It is private: you need an invite to it and
the GitHub CLI logged in (`gh auth login`). You also need a **Shadow key** (`shk_...`),
which you get from whoever invited you.

Current build: `8565711`
SHA-256 of the bundle: `ee811a98bc38db1d4de0414dfe9f7c91023a0d913998b34f4b444fdf5565dd9a`

## 1. Install (macOS 12+, Apple Silicon or Intel)

Open a new Terminal window, then:

```sh
cd ~/Downloads
curl -fL --connect-timeout 4 \
  -H "Authorization: Bearer $(gh auth token)" -H "Accept: application/octet-stream" \
  -o shadow-macos.tar.gz \
  https://api.github.com/repos/raiharsh88/shadow-releases/releases/assets/839905161
shasum -a 256 shadow-macos.tar.gz        # must print the SHA-256 above
tar -xzf shadow-macos.tar.gz
sh shadow-*-macos/install.sh
```

The same download without curl:
`gh release download --repo raiharsh88/shadow-releases --pattern '*-macos.tar.gz' --clobber`

The installer puts `shadow` in `~/.local/bin` (no sudo) and downloads Mutagen, the file-sync
tool, if you do not have it. It changes nothing else. Use the script; do not move the binary
by hand (macOS would block it).

Check: `shadow version` prints `8565711`. If the command is not found, run the PATH line
the installer printed and open a new Terminal window.

## 2. Log in (before anything else)

```sh
shadow login          # paste your key; nothing is shown while you paste
shadow whoami         # shows the machine your key gives you
```

Do this before `shadow up`. Without a login, `shadow up` looks for a server of your own
and, if the Hetzner CLI is set up on your Mac, creates a paid one.

## 3. Start in a project

```sh
cd your-project
shadow up
```

- The first run prepares the server (Node or Python in your Mac's versions, your packages).
  Expect about 10 to 60 seconds; later runs take about 2 seconds.
- It asks once: "Route this Mac's shell commands and Claude Code through Shadow?"
  **Yes** adds one line to your zsh start-up files (the originals are saved as
  `<file>.before-shadow`) and one setting to Claude Code. **No** changes neither; you can
  then route only Claude Code with `shadow gate install`.
- After a yes, open a new Terminal window and restart any running Claude Code session.

Then work as usual: `npm test`, `npm run dev`, `pytest` run on the server, and
`localhost` ports of the server's dev servers open on your Mac.

## Useful commands

| Command | What it does |
|---|---|
| `shadow status` | is this project up, and on which machine |
| `shadow doctor` | checks the Mac side and the connection |
| `shadow down` | stop sync and the connection for this project |
| `shadow logout` | sign this Mac out (then `shadow login` with another key) |
| `shadow hook uninstall` | take the line out of your shell start-up files |
| `shadow gate uninstall` | take the setting out of Claude Code |

## If something is off

- **`shadow up` connects to an address you do not know:** the project has an old
  `.shadow/` folder with its own server setting, which wins over your login. Move that
  folder away and run `shadow up` again.
- **"Waiting for your cloud machine to accept SSH" does not end:** the machine behind your
  key is off or unreachable. Press Ctrl-C and tell whoever gave you the key.
- **The download sits at 0 bytes:** one of GitHub's download addresses is not answering;
  the `--connect-timeout 4` above skips it. Run the command again.

## Remove

```sh
sh shadow-*-macos/install.sh --uninstall           # add --purge to delete ~/.shadow too
```

Full guide: [QUICKSTART.md](QUICKSTART.md).
