# dotfiles

Personal setup scripts for macOS and Debian/Ubuntu-based systems.

## Installation

Clone the repository.

For most users, HTTPS is the recommended option:

```bash
git clone https://github.com/Miklakapi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

If you already have GitHub SSH access configured, you can use SSH instead:

```bash
git clone git@github.com:Miklakapi/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

## Setup scripts

Run all setup scripts:

```bash
./run
```

This runs all executable scripts from the `runs/` directory in alphabetical order:

```text
core zsh bin fonts tmux git node python golang nvim nvim-config docker tmk toss
```

Run only one setup script:

```bash
./run core
./run nvim
./run tmux
```

Available setup scripts:

| Script   | Description                                                                                                                                                   |
| -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `bin`    | Adds custom dotfiles commands from `bin/` to `PATH`, enables Zsh completions from `completions/`, and installs `lsof` if needed.                              |
| `core`   | Installs common CLI tools used by the rest of the setup.                                                                                                                                                                                             |
| `docker` | Installs Docker on Ubuntu and Debian using the official Docker repository and adds the current user to the `docker` group.                                             |
| `fonts`  | Installs JetBrains Mono Nerd Font using Homebrew on macOS or downloads it manually on Linux.                                                                  |
| `git`    | Installs Git, applies global Git defaults and ignore rules, and asks for missing user details.                    |
| `golang` | Installs Go using Homebrew on macOS or the official Go tarball on Linux, then adds Go paths to `~/.zshrc`.                                                    |
| `node`   | Removes old nvm configuration, installs fnm, configures it in `~/.zshrc`, and sets the Node.js version pinned in the script as default.                       |
| `nvim`   | Installs Neovim, on Linux the version pinned in the script, and adds `vim=nvim` alias to `~/.zshrc`.                                                                                                                      |
| `nvim-config` | Installs the dependencies of my Neovim config, clones or updates it and restores its plugins from `lazy-lock.json`. |
| `python` | Installs uv, installs a Python version through uv, and configures uv shell integration in `~/.zshrc`.                                                         |
| `tmux`   | Installs tmux and clipboard support and copies the tmux config.                                                                     |
| `zsh`    | Installs Zsh, makes it the default on Linux, and configures prompt, colors, completion, suffix and `claude` aliases, `zmv`, and pager in `~/.zshrc`.          |
| `tmk`    | Installs [tmk](https://github.com/Miklakapi/tmk) and configures it in `~/.config/tmk/`.                                                                       |
| `toss`   | Installs [toss](https://github.com/Miklakapi/toss).                                                                                                           |

Run a profile, which is a list of scripts in `profiles/`:

```bash
./run dev
```

`dev` is the full setup for a development machine, `server` is for a machine nobody develops on: among others, Neovim without any config or plugins.

`core` always runs, then you choose the other scripts from a list:

```bash
./run pick
```

Preview what would be executed without running the scripts:

```bash
./run --dry
./run nvim --dry
```

### Zsh file helpers

The `zsh` setup configures suffix aliases for opening files directly from the shell.

Examples:

```bash
README.md
package.json
index.html
main.go
app.log
```

Default behavior:

| File type                                                      | Action                                    |
| -------------------------------------------------------------- | ----------------------------------------- |
| Code files like `.go`, `.js`, `.ts`, `.php`, `.lua`, `.py`     | Opens in `nvim`                           |
| Text/config files like `.md`, `.txt`, `.yaml`, `.toml`, `.env` | Opens with `bat`                          |
| `.json`                                                        | Formats with `jq` and previews with `bat` |
| `.html`, `.htm`                                                | Serves the file directory with `serve`    |
| `.log`                                                         | Opens with `less`                         |

The setup also loads `zmv` for batch renaming in Zsh:

```bash
zmv '(*).log' '$1.txt'
```

`less` is configured with useful defaults for logs and long output:

```bash
export LESS='-R -S -i -M'
```

## Commands

Custom commands are stored in the `bin/` directory.

After running:

```bash
./run bin
```

they are available from anywhere in the terminal.

Zsh completions for supported commands are stored in `completions/` and loaded automatically by the setup.

| Command         | Usage                                     | Description                                                                                                                |
| --------------- | ----------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| `kill-port`     | `kill-port 3000`                          | Kills processes listening on a given port.                                                                                 |
| `port-info`     | `port-info 3000`                          | Shows processes listening on a given port.                                                                                 |
| `net-info`      | `net-info`                                | Shows current network status, connection type, IP addresses, gateway, DNS, and MAC address.                                |
| `ensure-docker` | `ensure-docker`                           | Ensures Docker is running; starts Docker Desktop on macOS or shows a Linux start command.                                  |
| `sizes`         | `sizes [directory]`                       | Shows sizes of entries in a directory, sorted by size.                                                                     |
| `serve`         | `serve [path] [port]`                     | Serves a file or directory over HTTP using `uv` or `python3`.                                                              |
| `search`        | `search [query]`                          | Searches project files with `ripgrep`, previews matches with `bat`, and opens the selected result in your editor.          |
| `find-file`     | `find-file [options] [directory] [query]` | Searches files by name or path with `fd`, previews them with `bat`, and opens the selected file in your editor.            |
| `cmds`          | `cmds`                                    | Shows available project and global commands. Project commands are listed first and highlighted with a different color.     |

### `search`

Interactive project search powered by `ripgrep`, `fzf`, and `bat`.

It updates results as you type, shows a highlighted preview on the right, and opens the selected match in `$VISUAL`, `$EDITOR`, `nvim`, or `vim`.

### `find-file`

Interactive file search powered by `fd`, `fzf`, and `bat`.

It searches files by name or path, shows a preview of the selected file on the right, and opens it in `$VISUAL`, `$EDITOR`, `nvim`, or `vim`.

By default, it respects ignore rules such as `.gitignore`.

Use `--all` to include hidden and ignored files while still excluding `.git`:

```bash
find-file --all
```

A directory can be passed without changing the current working directory:

```bash
find-file ./packages
find-file ./packages controller
find-file --all ./packages
```

### `port-info`

Shows which process is listening on a given port.

Example output:

```text
PORT     PID        COMMAND        ADDRESS        USER
3000     12345      node           *:3000         kacper
```

### `net-info`

Shows a compact overview of the current network connection.

Example output:

```text
Network
-------

Status:       online
Connection:   Wi-Fi
Wi-Fi name:   MyNetwork
Local IP:     192.168.1.24
Public IP:    203.0.113.10
Gateway:      192.168.1.1
DNS:          1.1.1.1, 8.8.8.8
MAC address:  aa:bb:cc:dd:ee:ff
```

## Projects

Every project gets its own tmux session, handled by [tmk](https://github.com/Miklakapi/tmk). `prefix` + `f` opens the project list.

`./run tmk` asks where your projects are and sets up the windows of a new session. To change them, edit the files in `~/.config/tmk/`, described in the [documentation of tmk](https://github.com/Miklakapi/tmk#documentation).

## Test Ubuntu setup

Build test image:

```bash
docker build -f tests/ubuntu.Dockerfile -t dotfiles-ubuntu .
```

Run test container:

```bash
docker run --rm -it dotfiles-ubuntu
```

Remove test image:

```bash
docker rmi dotfiles-ubuntu
```
