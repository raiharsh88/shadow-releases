# Shadow quickstart

Shadow runs your project's heavy commands (`node`, `npm`, `pnpm`, `python`,
`pytest`, `vite`, ...) on a Linux server over SSH while they look local: same
paths, same output, `localhost:3000` still works. Files sync both ways.
`git`, `gh`, `claude`, `docker` and your credentials stay on your Mac.

## 1. What you need

On the Mac:

- macOS 12 or later, Apple Silicon or Intel (the bundle has one binary for both).
- Xcode Command Line Tools, for `git`. Check: `xcode-select -p`. If that fails: `xcode-select --install`.
- An SSH key: `ls ~/.ssh/id_ed25519` (if it is missing: `ssh-keygen -t ed25519`).
  If the key has a passphrase, load it once: `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`.
  Shadow connects without prompting, so a key that needs a passphrase typed in does not work.
- Mutagen, the file-sync tool. The installer downloads it from github.com (about 100 MB)
  when it is missing. With Homebrew you can also run `brew install mutagen-io/mutagen/mutagen`.
- Homebrew and Claude Code are not required.
- Shell: zsh (the macOS default) or bash. fish is not hooked (see the end of step 4).

A server, one of:

- **A Shadow key** (someone gave you one): your cloud machine comes with your account.
  You need no server, no SSH key and no Hetzner account; step 3 is `shadow login`.
- **A Linux server you already have** that you can reach with `ssh root@<server-ip> true`
  with no password prompt, and that can reach the internet (Shadow installs Node/Python
  there with `mise`). Use root: sharing `localhost` between the machines needs it.
  Tested on Ubuntu 24.04, x86_64. arm64 servers are supported by the build but untested.
- **Or a Hetzner Cloud account**: Shadow creates and deletes the server for you.
  It needs the `hcloud` CLI (`brew install hcloud`) with an API token:
  `hcloud context create shadow` (Hetzner Console > your project > Security > API tokens, Read & Write).
  The server bills hourly until you delete it; Shadow prints the hourly price as it creates it.

## 2. Install

You got a file `shadow-<version>-macos.tar.gz` (and its SHA-256). In Terminal:

```sh
cd ~/Downloads
shasum -a 256 shadow-*-macos.tar.gz     # compare with the SHA-256 you were given
tar -xzf shadow-*-macos.tar.gz
sh shadow-*-macos/install.sh
```

The installer:

- puts `shadow` in `~/.local/bin` (no sudo; `SHADOW_BIN_DIR=/some/dir` to change it),
- checks the binary against `SHA256SUMS`,
- removes the macOS quarantine flag from it (see "Gatekeeper" below),
- installs Mutagen into `~/.local/share/shadow/` if you do not have it,
- changes nothing else: no shell start-up files, no Claude Code settings, no servers.

If it says `~/.local/bin` is not on your PATH, run the line it prints and open a new terminal.
Check: `shadow version`.

Running the installer again upgrades in place.

## 3. Point Shadow at a server (once)

With a Shadow key:

```sh
shadow login          # paste the key when asked; it is not shown, and is kept in the macOS Keychain
```

(`shadow whoami` shows who is logged in, `shadow logout` signs this Mac out.) Then go
to step 4: `shadow up` gets your cloud machine from your account, waiting while it is
prepared. The first `shadow up` in a terminal asks once whether to route this Mac's
shell commands and Claude Code through Shadow; answer Return (yes).

Your own server:

```sh
shadow init --global root@<server-ip>
# with a specific key:  shadow init --global root@<server-ip> -i ~/.ssh/<key>
```

Hetzner: nothing to do here once `hcloud` has a context. The first `shadow up` creates a
server called `shadow-<your Mac user name>` without asking, and says so.

Then check the Mac side:

```sh
shadow doctor
```

## 4. First `shadow up`

```sh
cd ~/code/your-project
shadow up
```

It connects, uploads a small helper to the server, copies the project to the same
path on the server, installs the toolchain and dependencies there (`npm ci`, `pnpm
install`, `uv sync`, ...), starts the two-way sync and the port sharing. The first run
takes a few minutes; later ones are quick. It may open a page in your browser once
(the map of your projects; `shadow app` opens it again).

Now run commands through Shadow, any of:

```sh
shadow run -- npm run dev      # one command on the server
shadow shell                   # a shell where node/npm/python... run on the server
shadow hook install            # every new zsh/bash terminal, inside up projects
```

`shadow hook install` adds one line to `~/.zshenv`, `~/.zprofile` and `~/.zshrc` (and to
`~/.bashrc` / `~/.bash_profile` if you use bash or have those files). It keeps a
`<file>.before-shadow` copy of each existing file it edits. After
it, open a new terminal: inside the project the prompt starts with `☁ shadow` and each
routed command prints where it ran. Outside an up project nothing changes.

fish users: the hook does not support fish. Use `shadow shell` or `shadow run -- <cmd>`.

Optional, for Claude Code: `shadow gate install` makes Claude Code run its shell
commands through Shadow (it edits `~/.claude/settings.json`; `shadow gate uninstall` undoes it).

### Other repos next to it (the workspace)

The first `shadow up` on a terminal also asks, once:

```text
Mirror other git repos under ~/code on demand, when a command needs them? [Y/n]
```

With yes (or `shadow up --yes`), `~/code` becomes a **workspace root**. From then on,
while any project is up, a heavy command (node, npm, python, a dev server, `make`,
a project script) in another git repo under `~/code`, or in a git worktree of one,
brings that repo up first and then runs on the server: you never run `shadow up`
there. The command waits and prints where it is (`mirroring api: installing
packages (20s)`). A command from Claude Code waits at most 100 s
(`workspace.wait_sec` in `~/.shadow/config.json`); past that it stops with exit
status 75 and "run the command again in a moment" while the setup carries on, and
the retry finds it ready. Plain `ls`, `cat`, `git` or an editor never start this.
A repo outside every workspace root runs on the Mac, with one line saying so (once
a day). With nothing up, nothing changes.

```sh
shadow workspace list               # the roots (and folders you said no to)
shadow workspace add ~/work         # another one
shadow workspace remove ~/code
shadow status --all                 # every up repo, its worktrees, setups in progress
shadow down --all                   # take every repo down
```

A repo you take down with `shadow down` in it stays down: its commands run on the Mac
(one line says so) until you run `shadow up` there again.

A failed setup (server unreachable, ...) makes the command fail with the reason
and the log path (exit 75) instead of running on the Mac; `SHADOW_ROUTE=local`
runs one command on the Mac anyway. Your home folder, `/` and `/tmp` are never
workspace roots.

### Private npm packages (GitHub Packages and similar)

If the project's `.npmrc` maps a scope to a private registry with a token line, for example

```ini
@your-org:registry=https://npm.pkg.github.com
//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}
```

and the project installs with npm (in at least one folder), `shadow up` starts a small **registry relay** on the
Mac. The server's npm asks the relay for your private packages; the relay adds the
token on the Mac and fetches them. The token is never sent to the server. Public
packages still download straight from registry.npmjs.org on the server.

The relay finds the token on the Mac, in this order: the variable named in the
`.npmrc` (`NODE_AUTH_TOKEN`) if it is set in the terminal you ran `shadow up` from,
a token for that registry in the project's `.npmrc` or your `~/.npmrc`, and for
GitHub Packages your GitHub CLI login (`gh auth token`; the token needs the
`read:packages` scope: `gh auth refresh -s read:packages`). `shadow up` prints one
line saying which registry is relayed and where the token comes from, or what to set
when there is none. `shadow status` shows the same on its `registry:` line, and an
`install:` line when the last dependency install failed.

Not covered by the relay (the token variable is then passed from your terminal to the
server's install, as before, and `shadow up` says so): pnpm, yarn and bun installs and
commands (in a project that mixes them with npm, only npm commands use the relay), a
second private registry, `_auth` / username-and-password logins, and tokens for
registry.npmjs.org itself. `SHADOW_RELAY=off shadow up` turns the relay off.

## 5. Check it works

```sh
shadow status                  # session, sync, forwarded ports
shadow doctor                  # Mac + server checks; "all checks passed"
shadow which -- node --version # says whether a command would run locally or remotely
shadow run -- uname -a         # prints Linux ... from the server
```

Start a dev server with `shadow run -- npm run dev` and open `http://localhost:3000`
on the Mac.

## 6. What Shadow puts on your Mac

| Where | What |
| --- | --- |
| `~/.local/bin/shadow` | the program (and `~/.local/bin/mutagen` if the installer added Mutagen) |
| `~/.local/share/shadow/mutagen-v*` | Mutagen, if the installer added it |
| `~/.shadow/` | all state: config, per-project settings, logs, command log, shims, Mutagen data |
| `/tmp/shadow-<uid>/` | SSH connection sockets while a project is up |
| start-up files | one line each, only after `shadow hook install` |
| `~/.claude/settings.json` | one setting, only after `shadow gate install` |

Nothing is written into your project. Nothing runs at login. While a project is up,
background processes run as you: one SSH connection, a connection keeper, a Mutagen
daemon per project, a small audit helper, and the map page server if it was opened.

## 7. Turn it off, uninstall

```sh
cd ~/code/your-project && shadow down     # stop sync, port sharing and the connection
shadow down --all                         # every project that is up (and setups in progress)
shadow down --delete-server               # Hetzner only: also delete the server (asks first)
```

Uninstall completely (from the folder you installed from):

```sh
sh shadow-*-macos/install.sh --uninstall --purge
```

That runs `shadow uninstall --purge` (also deletes `~/.shadow`: logs, settings, server
records), then removes the binary and the Mutagen the installer added. Without
`--purge`, `~/.shadow` is kept.

`shadow uninstall` refuses while a project is up or a Shadow-made Hetzner server still
exists (run `shadow down` / `shadow server delete` first). It removes the shell hook
lines, the Claude Code gate, the shims and the background helpers. Open a new
terminal afterwards.

Without the bundle at hand: `shadow down` in each project, then
`shadow uninstall --purge`, then `rm ~/.local/bin/shadow` (and `~/.local/bin/mutagen`
plus `~/.local/share/shadow` if the installer added them).

## Gatekeeper

The binary is not signed by an Apple Developer ID. A file that arrived through a
browser, AirDrop, Mail or Messages carries a quarantine flag, and macOS kills an
unsigned program with that flag as it starts (`zsh: killed`, or a dialog saying
Apple cannot check it). `install.sh` removes the flag from what it installs. If you
copied the binary by hand instead:

```sh
xattr -d com.apple.quarantine ~/.local/bin/shadow
```

## When something fails

- `shadow doctor` lists what is missing on the Mac and, inside a project, on the server.
- `cannot reach root@...: Permission denied (publickey)`: `ssh root@<server-ip> true` must
  work without a prompt first.
- `Mutagen ... is not installed`: rerun the installer, or `brew install mutagen-io/mutagen/mutagen`.
- Behind a corporate proxy: Shadow needs a direct SSH connection (port 22) to the server;
  `HTTPS_PROXY` does not apply to SSH. A `ProxyJump` for the server in `~/.ssh/config` works.
