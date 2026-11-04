#!/usr/bin/env bash
# Bootstrap dotfiles via Ansible (hybrid: Ansible orchestrates, stow symlinks).
# Installs Ansible if missing, then runs the playbook against localhost.
#
# Usage:
#   ./bootstrap.sh -K                      # full setup (-K prompts for sudo)
#   ./bootstrap.sh --tags stow             # just re-link dotfiles (no sudo)
#   ./bootstrap.sh -K -e install_desktop=false   # server (vim, no neovim)
# Any extra args are passed straight through to ansible-playbook.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v ansible-playbook >/dev/null 2>&1; then
	echo "→ Installing Ansible..."
	sudo apt update
	sudo apt install -y software-properties-common
	if grep -qi 'ID=ubuntu' /etc/os-release 2>/dev/null; then
		sudo add-apt-repository -y ppa:ansible/ansible
		sudo apt update
	fi
	sudo apt install -y ansible
fi

# Initialize git submodules (e.g. TPM), if any are declared.
git -C "$REPO_DIR" submodule update --init --recursive

cd "$REPO_DIR/ansible"
exec ansible-playbook site.yml "$@"
