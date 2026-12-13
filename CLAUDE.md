# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal dotfiles repository managed with GNU Stow and Make, designed to work across Windows, WSL, and Linux environments. The repository uses a package-based structure where each directory (`bash/`, `git/`, `vim/`, `tmux/`, `matplotlib/`, `claude/`, `vscode/`) represents an independent configuration package that can be stowed separately.

## Key Architecture Decisions

### Stow-based Symlink Management
- Each package directory mirrors the target filesystem structure
- Most packages stow to `~` (home directory)
- Exception: `matplotlib/` stows to `~/.config/` instead of `~`
- The Makefile wraps stow commands for convenience and consistency

### Cross-Platform Strategy
- **WSL/Windows Integration**: VSCode config is managed via `vscode-fetch` and `vscode-push` targets that copy files between WSL and Windows paths
- **Machine-Specific Config**: `config.mk` (git-ignored) overrides default variables like `VSCODE_WIN_USER` for per-machine customization
- **Matplotlib**: Uses `MPLCONFIGDIR` environment variable (exported in `.bashrc`) to work consistently across all platforms and virtual environments

### Plugin Management
- **Vim**: Uses [vim-plug](https://github.com/junegunn/vim-plug) for plugin management, auto-installed on first run
- **Tmux**: Uses [TPM](https://github.com/tmux-plugins/tpm) (Tmux Plugin Manager) included as a git submodule at `tmux/.tmux/plugins/tpm`
- Both plugin managers are invoked automatically by their respective `stow-*` Makefile targets

### Git Privacy Configuration
- Uses GitHub no-reply email: `free41@users.noreply.github.com`
- Author name: `free41`
- Default branch: `dev` (not `main` or `master`)
- When rewriting commit history, the no-reply email must be preserved

## Common Commands

### Setup and Installation
```bash
make all              # Full setup: init submodules, stow all packages, install plugins
make stow             # Stow all packages (bash, git, vim, tmux, matplotlib, claude)
make stow-adopt       # Stow with --adopt (useful for initial setup, merges existing files)
git submodule update --init --recursive  # Initialize TPM and other submodules
```

### Managing Individual Packages
```bash
make stow-<package>    # Install specific package (bash, git, vim, tmux, matplotlib, claude)
make unstow-<package>  # Remove specific package symlinks
make stow-vim          # Stow vim + auto-install vim-plug plugins
make stow-tmux         # Stow tmux + auto-install TPM plugins
make stow-claude       # Stow Claude Code settings and global CLAUDE.md
```

### VSCode Sync (WSL/Windows)
```bash
make vscode-fetch               # Copy VSCode settings from Windows to repo
make vscode-push                # Copy VSCode settings from repo to Windows
make vscode-extensions-backup   # Export installed extensions to vscode/extensions.txt
make vscode-extensions-install  # Install extensions from vscode/extensions.txt
```

## Important Configuration Details

### Color Scheme
- **Theme**: Everforest Dark Hard color scheme is used consistently across neovim, tmux, and bash prompt
- **Neovim**: Uses `sainnhe/everforest` plugin
- **Tmux**: Inline Everforest colors (no TPM required)
- **Bash**: Prompt uses Everforest RGB colors (green/blue/yellow/red segments)

### Vim (vim/.vimrc)
- Nord color scheme with true color support
- Leader key: Space
- Plugins: vim-tmux-navigator, tagbar, NERDTree, minimap.vim, fzf, vim-commentary, vim-surround
- Auto-generates ctags on save for common file types

### Tmux (tmux/.tmux.conf)
- Everforest Dark Hard color scheme (inline, no TPM)
- Prefix: Ctrl+a (instead of Ctrl+b)
- Seamless navigation with vim using Ctrl+hjkl
- TPM plugins are installed automatically by `make stow-tmux`
- Manual plugin installation: `Ctrl+a I` (capital i) inside tmux

### Matplotlib (matplotlib/matplotlibrc)
- 3.3" × 3.0" figures at 300 DPI
- Paul Tol's vibrant colorblind-safe palette (#EE7733, #0077BB, #33BBEE, #EE3377, #CC3311, #009988, #BBBBBB)
- Cycles through both colors AND markers (o, s, ^, v, D, p, *)
- Default style: markers only, no lines (`lines.linestyle: None`)
- Requires `MPLCONFIGDIR="$HOME/.config/matplotlib"` in shell environment

### Git Aliases
The `.gitconfig` includes shortcuts:
- `git st` → status
- `git co` → checkout
- `git br` → branch
- `git ci` → commit
- `git lg` → log --oneline --graph --decorate --all

### Claude Code Configuration
- **Settings**: [claude/.claude/settings.json](claude/.claude/settings.json) - Claude Code preferences (model, plugins, effort level)
- **Global Instructions**: [claude/CLAUDE.md](claude/CLAUDE.md) - Global guidance applied to all projects
- **Repository Instructions**: This file ([CLAUDE.md](CLAUDE.md)) - Specific guidance for this dotfiles repository
- Stowed to `~/.claude/` and `~/CLAUDE.md` - changes to stowed files automatically sync to repo via symlinks

## Adding New Packages

1. Create new directory with filesystem structure (e.g., `tmux/.tmux.conf`)
2. Add `stow-<package>` and `unstow-<package>` targets to Makefile
3. Add package to main `stow` and `unstow` targets
4. Update `.PHONY` declaration and `help` target
5. If the package stows to a non-home location (like matplotlib → `~/.config`), create the target directory first in the stow command

## When Making Changes

- Always update the README.md if adding new packages or significant features
- Color scheme changes should maintain Nord consistency across vim and tmux
- Matplotlib configuration changes should maintain Paul Tol color scheme consistency
- VSCode extensions should be backed up after installing new ones
- Machine-specific paths go in `config.mk`, never commit them to `config.mk.example`
- When adding new tmux plugins, add them to `.tmux.conf` under the `# List of plugins` section
- When adding new vim plugins, add them to `.vimrc` in the `call plug#begin()` section

## Ansible

Ansible is replacing stow and the Makefile (on the `ansible` branch until it
matches them). It is a learning project: follow Jeff Geerling's *Ansible for
DevOps* and his
[mac-dev-playbook](https://github.com/geerlingguy/mac-dev-playbook).

How to work:

- One step at a time: write the files, explain each line, run it, then stop for
  review before committing. Keep commits very small.
- Dry-run first: `ansible-playbook main.yml --check --diff`. Tasks with
  `become` need `-K` (sudo password), which the user runs in their own
  terminal.

Layout (repo root, like mac-dev-playbook):

- `ansible.cfg`, `inventory` (INI), `main.yml`, `requirements.yml`.
- `default.config.yml` holds defaults (package lists, `configure_*` flags); a
  gitignored `config.yml` overrides them per machine.
- **Task file** (`tasks/<thing>.yml`, via `import_tasks`): small setup every
  machine gets, such as apt packages.
- **Role** (`roles/<name>/`): a whole service or tool with its own install and
  config, such as claude. Its config files live in the role's `files/` or
  `templates/`. Gate optional ones with `when: configure_<name>`.
- Galaxy roles and collections are pinned in `requirements.yml`.
- **Every role variable is also listed in `default.config.yml`** (grouped by
  role, next to its `configure_<name>` flag), so all knobs are visible in one
  place. Keep it in sync with each role's `defaults/main.yml`.
- **Flat roles:** nothing deeper than `roles/<role>/files/<file>`. Link files
  into `~` one by one and let Ansible create the folders on the home side.
  Exception: Claude skills mirror their installed folder,
  `files/skills/<name>/SKILL.md`.
- **Shell setup belongs to the role:** `.bashrc` sources `~/.bashrc.d/*.sh`;
  each role links its own aliases and functions there as `<role>.sh`.
- Role dependencies go in `meta/main.yml` (nvim depends on rust for blink.cmp).
- nvim plugins are cloned by the nvim role, pinned to commits in its defaults;
  no plugin manager. Bump a version to update a plugin.
- The apt cache is updated once in `pre_tasks` (untagged); apt tasks in roles
  don't set `update_cache`. A `--tags <role>` run as the user therefore needs
  no sudo when the packages are already installed:
  `ansible-playbook main.yml --tags nvim -e ansible_become=false`.
- Roles are self-contained (so one can be split out later): a role installs its
  own packages and owns its config files; it reads only its own variables.

Managing files in `~` (decided 2026-12-06):

- **Symlink** (`ansible.builtin.file: state=link`) files we own entirely:
  tmux, nvim, vim, Claude hooks. Edits in `~` land in the repo.
- **`blockinfile`** for CLAUDE.md: each repo owns a block marked
  `<!-- {mark} dotfiles -->` (homelab uses `<!-- {mark} homelab -->`).
  Anything outside the blocks is machine-local and never goes in git (the work
  computer keeps proprietary notes there). The block text comes from the role's
  `files/`.
- **Merge managed keys** into Claude's `settings.json` (read, `combine`, write
  back): Claude Code writes the file too, and machines differ.
- **`lineinfile`** for files the OS or a package owns (sshd, sysctl, fstab).
- Not `geerlingguy.dotfiles`: it clones the repo itself and links files from
  the repo root, which fights self-contained roles.

Style:

- `.yml` extension; `---` at the top of every file; a `name:` on every play
  and task, ending in a period.
- FQCN modules (`ansible.builtin.apt`), `true`/`false` booleans.
- Facts as `ansible_facts['hostname']`, not top-level `ansible_hostname`
  (deprecated, removed in ansible-core 2.24; the book predates this).
- Role variables are prefixed with the role name (`claude_...`).
- `become: true` on the tasks that need it, not the whole play.
- Tag every task file and role (`tags: ['packages']`).
- Keep the cows (no `nocows`).
- The managed-node Python is `/usr/bin/python3` (set in `inventory`): modules
  like `apt` need system bindings, and `become` must not run a user-writable
  interpreter. Ansible itself is installed with `uv tool install ansible-core`.
