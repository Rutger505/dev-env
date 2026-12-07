# dev-env

Setup for my two Omarchy (Arch + Hyprland) machines, desktop and laptop: packages, dotfiles linked with GNU Stow, and a few scripts. It's also installed on the headless agent VM (`zeroclaw`, plain Arch without Omarchy or a graphical session), where only the packages, the stowed configs and the update timer matter. Keep anything graphical (Hyprland, ydotool, desktop apps) from breaking or running there, checked with `~/.local/share/omarchy`. Don't add distro detection or abstractions for other systems.

## Git workflow

Rocky (the agent on the `zeroclaw` VM): work on a branch in a worktree `~/Source/dev-env-<name>` of the live checkout, never commit on `main` itself, no PR. Done: `git merge --no-ff <branch>` in the live checkout, then `git push` (or let the timer push) and `bin/dev-env-stow` if stowed files were added or removed. This overrides the global branch+PR rule for this repo.

Other agents (e.g. Claude Code on my laptop): no worktree, edit the live checkout directly. Only commit when I ask for it: finish the change, tell me what you did, and leave it at that, so I can review it before it exists as a commit.

The live checkout is `~/.local/share/dev-env`. The `dev-env-update-self` timer runs every minute there: it commits the nvim spell file, pushes local commits, fast-forwards to `origin/main` and restows. It refuses to run on a dirty tree and then touches `$DEV_ENV_ERROR_FILE`, which makes every new zsh print a sync error. So a commit I haven't asked for is on my other machines within a minute. I know a dirty tree blocks the sync, so when you finish with uncommitted changes, just say they aren't committed yet without explaining the sync or the shell error.

## Layout

- `install.sh`: the installer. Adds chaotic-aur, stows the configs (adopting Omarchy's defaults and restoring ours), picks optional groups with fzf, installs `install/packages.lst` plus the chosen lists with yay, then runs `install/*.sh` and the chosen `install/optional/*.sh`. One run plus a reboot must give a finished machine.
- `install/packages.lst`: packages every machine gets. One per line.
- `install/optional/<group>.lst` / `<group>.sh`: optional groups. The group name is the file name, a group can have a list, a script, or both.
- `install/*.sh`: setup steps, run alphabetically after the packages are installed.
- `install/omarchy-bloat.lst`: Omarchy packages that `install/remove-unused-applications.sh` removes.
- `bin/`: on `PATH`, not stowed.
- Everything else (`.config/`, `.claude/`, `.ssh/`) is stowed into `$HOME`. `.stow-local-ignore` lists what isn't.

## Rules

- Keep it minimal. No comments unless they explain a non-obvious why, no logging, no feature flags, no fallbacks for situations that can't happen on Omarchy.
- Every install script must be safe to rerun.
- Install scripts can rely on the configs being stowed, but not on anything that only exists after a reboot or re-login: the new groups, the zsh login shell, `environment.d`. Enable user units without `--now`, the reboot starts them.
- Environment variables live in both `.config/shell/env.sh` (zsh and uwsm) and `.config/environment.d/dev-env.conf` (systemd user services). Change both.
- Host-specific Hyprland config goes in `.config/hypr/<hostname>.lua`, which `hyprland.lua` loads automatically.
- nvim has its own rules in `.config/nvim/CLAUDE.md`.

## Commands

- `dev-env-stow`: restow the configs, which also prunes links to deleted files. Add `--adopt` when stow reports conflicts with existing files, then check `git diff` since the adopted files overwrite the repo copies.
- `hyprctl reload`: apply changes in `.config/hypr/`.
- `bash -n` and `shellcheck` (via `bunx shellcheck`) for scripts.
