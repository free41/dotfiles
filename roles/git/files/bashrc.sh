# git: aliases and helper functions

# Git aliases
alias gs='git status'
alias gc='git commit'
alias gcm='git commit -m'
alias gacm='git add --all && git commit -m'
alias gdc='git diff --cached'
alias gdv='git difftool'

# Git diff against dev branch
# Usage: gdd [file]           - diff current branch vs dev
# Usage: gdd -v [file]        - open diff in vim
gdd() {
    local use_vim=0
    local file=""

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -v|--vim)
                use_vim=1
                shift
                ;;
            *)
                file="$1"
                shift
                ;;
        esac
    done

    if [ $use_vim -eq 1 ]; then
        if [ -n "$file" ]; then
            vim -c "DiffviewOpen dev...HEAD -- $file"
        else
            git difftool dev...HEAD
        fi
    else
        if [ -n "$file" ]; then
            git diff dev...HEAD -- "$file"
        else
            git diff dev...HEAD
        fi
    fi
}

# Git worktree add
# Usage: gwa <branch-name>  - add worktree at <repo>/.worktrees/<branch>, tracking remote or creating new branch
# .worktrees/ is ignored via the repo's .git/info/exclude (local, never committed). If the new
# worktree has an executable .worktree-setup, it runs there with the main checkout's path as $1
# (e.g. to link in untracked .env files).
gwa() {
    if [ -z "$1" ]; then
        echo "Usage: gwa <branch-name>"
        return 1
    fi

    local branch="$1"
    local common_dir
    common_dir=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
    if [ $? -ne 0 ]; then
        echo "Error: not in a git repository"
        return 1
    fi

    # the main checkout, even when run from inside another worktree
    local main_root
    main_root=$(dirname "$common_dir")
    local worktree_path="$main_root/.worktrees/$branch"

    local exclude="$common_dir/info/exclude"
    mkdir -p "$(dirname "$exclude")"
    grep -qxF '/.worktrees/' "$exclude" 2>/dev/null || echo '/.worktrees/' >> "$exclude"

    git fetch --all --prune

    if git ls-remote --heads origin "$branch" | grep -q "$branch"; then
        git worktree add "$worktree_path" "$branch"
    else
        git worktree add -b "$branch" "$worktree_path"
    fi

    if [ $? -ne 0 ]; then
        echo "Error: failed to add worktree"
        return 1
    fi

    cd "$worktree_path" || return 1

    if [ -f ".pre-commit-config.yaml" ]; then
        echo "Found .pre-commit-config.yaml, installing pre-commit hooks..."
        GIT_CONFIG_GLOBAL=/dev/null uvx pre-commit install  # past the global hooksPath
    fi

    if [ -x ".worktree-setup" ]; then
        echo "Running .worktree-setup..."
        ./.worktree-setup "$main_root" || echo "Warning: .worktree-setup failed"
    fi

    echo "Worktree created at $worktree_path"
}

# Fetch and merge branch from remote
# Usage: gfm [branch]  - fetch, pull current branch, and merge branch (defaults to dev) into current branch
gfm() {
    local branch="${1:-dev}"
    local current_branch
    current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

    if [ $? -ne 0 ]; then
        echo "Error: not in a git repository"
        return 1
    fi

    echo "Fetching from remote..."
    git fetch --all || return 1

    echo "Pulling current branch ($current_branch)..."
    git pull || {
        echo "Warning: could not pull current branch (may not have upstream set)"
    }

    echo "Merging origin/$branch into current branch..."
    git merge "origin/$branch"
}

# Fetch and diff current branch against target branch in vim
# Usage: gfd [branch]  - fetch, pull, and diff current branch vs branch (defaults to dev) in vim
gfd() {
    local target_branch="${1:-dev}"
    local current_branch
    current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

    if [ $? -ne 0 ]; then
        echo "Error: not in a git repository"
        return 1
    fi

    echo "Fetching from remote..."
    git fetch --all || return 1

    echo "Pulling current branch ($current_branch)..."
    git pull || {
        echo "Warning: could not pull current branch (may not have upstream set)"
    }

    echo "Opening diff: $current_branch vs origin/$target_branch in vim..."
    git difftool "origin/$target_branch...HEAD"
}
