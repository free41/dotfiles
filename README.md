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

Config files are symlinked into `~`, so editing `~/.tmux.conf` edits the repo.
Two exceptions, because other things write to them: Claude's `settings.json`
gets the shared keys merged in, and `~/CLAUDE.md` gets a `<!-- dotfiles -->`
block; anything outside that block is left alone.

If a real file (not a link) is already where a config goes, the bash role moves
it aside as `<name>.orig`; other roles stop with "refusing to convert from file
to symlink" so you can decide what to keep.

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
