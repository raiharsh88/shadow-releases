# Shadow

Shadow runs your project's heavy commands (`node`, `npm`, `python`, `pytest`, ...) on a
Linux server while they look local: same paths, same output, `localhost:3000` still works.
Files sync both ways. `git`, `gh`, `claude` and your credentials stay on your Mac.

This repository holds the install bundle only. It is private: you need an invite to it and
the GitHub CLI logged in (`gh auth login`). You also need a **Shadow key** (`shk_...`),
which you get from whoever invited you.

Current build: `0df00d4`
SHA-256 of the bundle: `23daa958abacb1072665ed53a0fab2e8a8e3d8e66d7675aec1a57e6b0e6b42c2`

## 1. Install (macOS 12+, Apple Silicon or Intel)

One command, in a new Terminal window:

```sh
gh api -H "Accept: application/vnd.github.raw" repos/raiharsh88/shadow-releases/contents/get.sh | sh
```

It downloads the newest bundle, checks its SHA-256 and runs the installer. The installer
puts `shadow` in `~/.local/bin` (no sudo) and downloads Mutagen, the file-sync tool, if you
do not have it. It changes nothing else.

Check: `shadow version`. If the command is not found, run the PATH line the installer
printed and open a new Terminal window.

<details><summary>By hand, step by step</summary>

```sh
cd ~/Downloads
gh release download --repo raiharsh88/shadow-releases --pattern '*-macos.tar.gz' --clobber
shasum -a 256 shadow-*-macos.tar.gz        # compare with the release notes
tar -xzf shadow-*-macos.tar.gz
sh shadow-*-macos/install.sh
```

Use the script; do not move the binary by hand (macOS would block it).

</details>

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

## Private packages

If the project's `.npmrc` uses a private registry (for example GitHub Packages), you set
nothing: `npm` on the server fetches those packages through a small relay on your Mac, which
adds your token there. The token is taken from the variable your `.npmrc` names if it is
exported, else from `~/.npmrc`, else from your `gh` login. It is never sent to the server.
`shadow up` prints a "Registry relay" line when this is active. npm only for now: pnpm, yarn
and bun still need the token variable exported in the terminal you run `shadow up` from.

## More than one repo

The first `shadow up` on a terminal asks once whether other git repos in the same folder may
be mirrored on demand. After a yes, a heavy command in a sibling repo (or a worktree of it)
brings that repo up by itself, shows progress, and runs on the server; repos keep the same
paths there, so `../other-repo` works. A repo outside that folder runs on your Mac and says
so. `shadow workspace list | add <folder> | remove <folder>` changes the folders;
`shadow down` in a repo keeps that repo on your Mac until you run `shadow up` in it again.

## Useful commands

| Command | What it does |
|---|---|
| `shadow status` | is this project up, and on which machine (`--all`: every repo) |
| `shadow doctor` | checks the Mac side and the connection |
| `shadow down` | stop sync and the connection for this project (`--all`: everything) |
| `shadow logout` | sign this Mac out (then `shadow login` with another key) |
| `shadow hook uninstall` | take the line out of your shell start-up files |
| `shadow gate uninstall` | take the setting out of Claude Code |

## If something is off

- **`shadow up` connects to an address you do not know:** the project has an old
  `.shadow/` folder with its own server setting, which wins over your login. Move that
  folder away and run `shadow up` again.
- **"Waiting for your cloud machine to accept SSH" does not end:** the machine behind your
  key is off or unreachable. Press Ctrl-C and tell whoever gave you the key.
- **The download stalls:** one of GitHub's download addresses is sometimes unreachable.
  Press Ctrl-C and run the command again.

## Remove

```sh
sh shadow-*-macos/install.sh --uninstall           # add --purge to delete ~/.shadow too
```

Full guide: [QUICKSTART.md](QUICKSTART.md).
