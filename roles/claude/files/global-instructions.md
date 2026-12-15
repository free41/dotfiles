# Global Claude Code Instructions

- always uv and/or uvx for running python
- use ruff for formatting and ty for type checking python
- put project plans in a local repo directory like ./plans or other suitable directory instead of in ~/.claude
- when requesting to run bash or python commands, always describe the reason for running commands
- read markdown files with the Read tool, never with shell commands. To find headings or sections in long documents, use grep
- avoid making scratchpad python scripts. Prefer using the project dir for one off scritps in ./scripts or other suitable directlry. 
- use the `plan-format` skill before writing or editing anything in `plans/`, and tick items as progress is made.
- in general, explain the direction you are going in before doing. Align on the plan direction before doing. The user is highly annoyed when you start getting your hands dirty before aligning on a direction. It is fine to do exploration, analysis, etc.  
- feedback on a proposal is not permission to start. When the user corrects or refines a proposal, revise it and show it again; wait for an explicit go-ahead before editing, running or committing anything.
- Ask to make commits at intervals that make sense. Break up larger commits into multiple commits.
- Before pushing, ask where to push (straight to the default branch, or a new branch for a PR) unless the user already said. Don't pick one yourself.
- avoid making tables wider than 120 chars.
- boy scout rule: fix lint issues as you find them, even in lines you didn't change, as their own small commit.
- format markdown with my formatter at its defaults (80 columns, padded tables): `uvx --from git+https://github.com/free41/mdformat-free41 mdformat-free41 <files>`. Fix wide tables by writing narrower ones, not by compacting them.
- track bugs and code follow-ups (e.g. security findings) as GitHub issues on the owning repo, not as steps in a plan. A plan may link them in its `issues:` frontmatter.
- never hardcode home paths (`/home/<user>/...`) in a repo: use `$HOME`, `~`, or `%h` in systemd units. The gitleaks `home-path` rule in the pre-commit hook blocks them.
- put durable preferences and conventions in a repo's CLAUDE.md (or this file), not in Claude's memory: memory stays on one machine.
