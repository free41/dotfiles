# Dotfiles

My shell, editor and tool setup for Ubuntu, Debian and WSL, applied with an
Ansible playbook that runs on the machine itself.

## Bootstrap a new machine

1. Install the basics, then uv and Ansible (Ansible runs from uv's own
   environment; nothing is pip-installed system-wide):

   ```bash
   sudo apt update && sudo apt install -y git curl python3-apt
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ~/.local/bin/uv tool install ansible-core
   ```

2. Clone the repo:

   ```bash
   git clone https://github.com/free41/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

3. Optional: write a `config.yml` for this machine (see below).

4. Dry run, then apply. `-K` asks for your sudo password once, for the tasks
   that install packages:

   ```bash
   ~/.local/bin/ansible-playbook main.yml -K --check --diff
   ~/.local/bin/ansible-playbook main.yml -K
   ```

5. Open a new shell. After the first run, `~/.local/bin` is on your `PATH`, so
   plain `ansible-playbook` works.

Run the playbook again any time; a second run should report `changed=0`.

## Per-machine settings: `config.yml`

Every setting and its default lives in `default.config.yml`. To change any of
them on one machine, create `config.yml` next to it (it is gitignored) with just
the values you want to override:

```yaml
---
# A server: no Claude Code, no nvim.
configure_claude: false
configure_nvim: false

# Old-school vim with my .vimrc.
configure_vim: true

# Work identity.
git_user_email: me@work.example
```

A list replaces the default list entirely, it does not add to it. To install
extra packages, copy the whole `apt_installed_packages` list into `config.yml`
and add to it.

## What gets set up

| Role     | Default | What it does                                             |
| -------- | ------- | -------------------------------------------------------- |
| (base)   | on      | apt packages from `apt_installed_packages`               |
| `bash`   | on      | `.bashrc`, `.bash_logout`, `.dircolors`, `~/.bashrc.d/`  |
| `claude` | on      | Claude Code, hooks, shared settings, the CLAUDE.md block |
| `git`    | on      | `~/.gitconfig`, global pre-commit hook, gitleaks         |
| `nvim`   | on      | neovim, its config, pinned plugins (pulls in `rust`)     |
| `python` | on      | uv and uv tools (ruff, ty)                               |
| `rust`   | on      | rustup with the stable toolchain                         |
| `tmux`   | on      | tmux and `.tmux.conf`                                    |
| `vim`    | off     | vim with `.vimrc`                                        |

Each role turns on and off with its `configure_<role>` flag and runs alone with
`--tags <role>`. Its files live in `roles/<role>/files/` (or `templates/`) and
reach `~` in one of four ways, named in the **How** column of each role's table
below:

| How      | What happens                                         | Edit in `~`?      |
| -------- | ---------------------------------------------------- | ----------------- |
| link     | symlink to the repo file                             | yes, edits repo   |
| template | rendered from a Jinja template with your settings    | no, edit the repo |
| merge    | repo keys merged into the file; other keys kept      | no, edit the repo |
| block    | repo text kept between markers; rest of file is kept | outside the block |

The copied kinds (template, merge, block) change only when the playbook runs:
edit the role's file and run its tag again.

If a real file (not a link) is already where a link goes, the bash role moves it
aside as `<name>.orig`; other roles stop with "refusing to convert from file to
symlink" so you can decide what to keep.

Most roles also link a shell snippet into `~/.bashrc.d/<role>.sh`, which
`.bashrc` sources, so each role owns its own aliases and functions.

## Base packages

Every machine gets the apt packages in `apt_installed_packages`
(`tasks/packages.yml`, tag `packages`): stow, curl, build-essential, ripgrep,
tree, fzf, make, iperf3, net-tools, traceroute and vim.

## bash

The shell itself: prompt, aliases, completion and `PATH`. On by default.

| Repo file           | In `~`           | How  |
| ------------------- | ---------------- | ---- |
| `files/bashrc`      | `~/.bashrc`      | link |
| `files/bash_logout` | `~/.bash_logout` | link |
| `files/dircolors`   | `~/.dircolors`   | link |

It also creates `~/.bashrc.d/` for the other roles' snippets.

What `.bashrc` sets up:

- An Everforest prompt bar: user and host, short path, git branch.

- `ls`, `l`, `ll`, `lll`: listings with folders first; `t`, `tt`: `tree` without
  build and cache folders.

- `r`: ranger, sourced so quitting it changes directory.

- `open`, `e`: Windows Explorer here (WSL only); `alert`: desktop notification
  when a long command ends.

- fzf lists files with `git ls-files` inside a repo; nvm loads if installed.

- Sources `~/.bash_aliases` (machine-local, not in git), then every
  `~/.bashrc.d/*.sh`.

Settings: `configure_bash`.

Notes: a fresh home has real copies from `/etc/skel`; the role moves them aside
as `.bashrc.orig` and so on before linking.

## claude

Claude Code, its settings, hooks, a skill and the global instructions. On by
default.

Installs Claude Code with the official installer
(`curl https://claude.ai/install.sh | bash`), once, into `~/.local/bin/claude`;
Claude Code updates itself after that.

| Repo file                      | In `~`                               | How   |
| ------------------------------ | ------------------------------------ | ----- |
| `files/settings.json`          | `~/.claude/settings.json`            | merge |
| `files/global-instructions.md` | `~/.claude/CLAUDE.md`                | block |
| `files/worktree-create.sh`     | `~/.claude/hooks/worktree-create.sh` | link  |
| `files/worktree-remove.sh`     | `~/.claude/hooks/worktree-remove.sh` | link  |
| `files/skills/plan-format/*`   | `~/.claude/skills/plan-format/*`     | link  |
| `files/bashrc.sh`              | `~/.bashrc.d/claude.sh`              | link  |

What it configures:

- **settings.json**: model, effort level, theme, enabled plugins, permission
  allow, deny and ask lists (deny covers `.env`, keys and credentials), and the
  worktree hooks. Claude Code writes this file too, so the role merges its keys
  in rather than linking: lists are unioned, so permissions you add locally
  survive.

- **CLAUDE.md**: the global instructions sit between `<!-- BEGIN dotfiles -->`
  and `<!-- END dotfiles -->`. Anything outside the markers is machine-local and
  never goes in git.

- **Worktree hooks**: `claude -w <name>` makes a worktree in
  `<repo>/.worktrees/<name>`, the same way `gwa` does (see git).

- **plan-format skill**: how plans in a repo's `plans/` folder are shaped.

- **Shell**: `claude-local` runs Claude Code against a local LM Studio server
  (set `LLMSTER_URL` in `~/.bash_aliases`).

Settings: `configure_claude`, `claude_md_path` (which file gets the block).

## git

Git identity and defaults, plus a global pre-commit hook that blocks secrets in
every repo. On by default.

Installs git from apt, and gitleaks from its GitHub release into `~/.local/bin`,
checksum-verified, at the pinned `git_gitleaks_version`.

| Repo file                | In `~`                           | How      |
| ------------------------ | -------------------------------- | -------- |
| `templates/gitconfig.j2` | `~/.gitconfig`                   | template |
| `files/pre-commit`       | `~/.config/git/hooks/pre-commit` | link     |
| `files/gitleaks.toml`    | `~/.config/git/gitleaks.toml`    | link     |
| `files/bashrc.sh`        | `~/.bashrc.d/git.sh`             | link     |

What it configures:

- **`.gitconfig`**: name and email from your settings, default branch `dev`,
  nvim as editor and diff tool, push sets up the remote branch, `core.hooksPath`
  pointing at the global hooks, and aliases `st`, `co`, `br`, `ci`, `lg`,
  `last`, `unstage`, `dv`.

- **pre-commit hook**: runs in every repo. Built-in secret patterns, then
  gitleaks with `gitleaks.toml` (adds a rule against hardcoded home paths),
  then, in `github.com/free41` repos without a committed `.private-repo` file, a
  check for private details such as LAN addresses and machine names (from
  `~/.config/git-private/terms`, kept out of git). Allow a false positive with
  `pragma: allowlist secret` on the line.

- **Shell**: `gs`, `gc`, `gcm`, `gacm`, `gdc`, `gdv` aliases, and:

  - `gwa <branch>`: add a worktree in `<repo>/.worktrees/<branch>`, install
    pre-commit hooks, run the repo's `.worktree-setup`.

  - `gdd [-v] [file]`: diff this branch against `dev`.

  - `gfm [branch]`: fetch, pull, and merge `origin/<branch>` (default `dev`).

  - `gfd [branch]`: fetch, pull, and open the diff against `origin/<branch>` in
    nvim.

Settings: `configure_git`, `git_user_name`, `git_user_email`,
`git_gitleaks_version`.

## nvim

Neovim, the main editor, with plugins pinned to exact commits. On by default;
pulls in the `rust` role to build blink.cmp.

Installs neovim, xclip, git, ripgrep and build-essential from apt.

| Repo file         | In `~`                          | How  |
| ----------------- | ------------------------------- | ---- |
| `files/init.lua`  | `~/.config/nvim/init.lua`       | link |
| `files/*.lua`     | `~/.config/nvim/lua/<name>.lua` | link |
| `files/bashrc.sh` | `~/.bashrc.d/nvim.sh`           | link |

Every other `.lua` file in `files/` is linked into `lua/` automatically, so a
new config module needs no task.

What it configures:

- **Config**: Space as leader, `options.lua`, `plugins.lua` (Everforest theme
  and plugin setup), `keymaps.lua`, and `lsp.lua` with native LSP for ty, ruff
  and pyright.

- **Plugins**: cloned into nvim's native package folder (`nvim_pack_dir`) and
  loaded at startup; there is no plugin manager. They include neo-tree,
  telescope, blink.cmp, aerial, fugitive, lualine, mini.map, vim-tmux-navigator
  and claudecode.nvim.

- **Shell**: `vim` runs `nvim`.

Notes on plugins:

- Each plugin is pinned to a commit in `nvim_plugins`. Bump the `version` to
  update one.

- A plugin already at its pin is skipped without touching the network. One that
  is missing or behind is fetched as that single commit (no branches, no tags).

- Plugins with a `build` (telescope-fzf-native, blink.cmp) are rebuilt when they
  change or their build output is missing.

Settings: `configure_nvim`, `nvim_pack_dir`, `nvim_plugins`.

## python

uv and the Python tools it installs. On by default. No config files.

Installs uv with its official installer (without letting it edit your shell
files), then each tool in `python_uv_tools` with `uv tool install`: ruff and ty
by default. Each is installed once; upgrade with `uv tool upgrade --all`.

Settings: `configure_python`, `python_uv_tools`.

## rust

The Rust toolchain. On by default, and pulled in by `nvim`.

Installs rustup with the stable toolchain into `~/.cargo`, once, without letting
it edit your shell files; update with `rustup update`.

| Repo file         | In `~`                | How  |
| ----------------- | --------------------- | ---- |
| `files/bashrc.sh` | `~/.bashrc.d/rust.sh` | link |

The snippet loads `~/.cargo/env`, which puts cargo and rustup on `PATH`.

Settings: `configure_rust`.

## tmux

tmux, from apt. On by default.

| Repo file         | In `~`                | How  |
| ----------------- | --------------------- | ---- |
| `files/tmux.conf` | `~/.tmux.conf`        | link |
| `files/bashrc.sh` | `~/.bashrc.d/tmux.sh` | link |

What `.tmux.conf` sets up:

- Prefix `Ctrl+a`; windows numbered from 1; mouse on; Everforest colors.

- Vim-style keys: `prefix s` and `prefix v` split, `prefix q` closes a pane,
  `prefix _` zooms, `prefix h` and `prefix l` change window.

- `Ctrl+h/j/k/l` moves between tmux panes and nvim splits alike
  (vim-tmux-navigator); `prefix Ctrl+l` clears the screen.

- New windows and splits open in the current folder; `prefix r` reloads the
  config.

The shell snippet turns off mouse reporting outside tmux, so scrolling after a
tmux session ends doesn't print escape codes.

Settings: `configure_tmux`.

## vim

Plain vim with my old `.vimrc`, for machines without nvim. **Off** by default:
nvim is the editor, and plain vim already comes with the base packages.

Installs vim from apt.

| Repo file     | In `~`     | How  |
| ------------- | ---------- | ---- |
| `files/vimrc` | `~/.vimrc` | link |

Settings: `configure_vim`.

## Everyday commands

```bash
ansible-playbook main.yml --tags nvim                        # one role
ansible-playbook main.yml --tags nvim -e ansible_become=false  # no sudo
ansible-playbook main.yml -K --check --diff                  # preview
```

The no-sudo form works when that role's packages are already installed.

## Layout

```text
main.yml             the playbook: which roles and tasks run
default.config.yml   every setting, with defaults
config.yml           your per-machine overrides (gitignored)
inventory            this machine, local connection
tasks/               small setup every machine gets (base packages)
roles/<name>/        one role per tool: tasks/, files/, defaults/
```

Not yet moved into roles: `obsidian/`, `vscode/`, `streamlit/` and `cosmic/`
still use the old `Makefile`.
