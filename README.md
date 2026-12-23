# Dotfiles

Personal dotfiles for exactly two supported platforms:

- Omarchy
- Apple Silicon macOS

Other Linux distributions, plain Arch installations, and Intel Macs are not
supported.

## Installation

Run the public bootstrap from a terminal:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/DarrenVictoriano/dotfiles/main/install.sh)"
```

The bootstrap performs these foundational steps before running the repository
setup:

- On Omarchy, update Omarchy and system packages through the supported updater.
- On Apple Silicon macOS, install Homebrew when it is missing.
- Install or upgrade to the latest stable Bash and Zsh packaged by the platform.
- Keep Zsh as the login shell without rebooting the machine.
- Move an existing `$HOME/code/dotfiles` checkout to `dotfiles_bak`, using a
  timestamped suffix rather than overwriting an existing backup.
- Clone this repository and its submodules over HTTPS.

Set `DOTFILES_DIR` to use a checkout path other than `$HOME/code/dotfiles`.

The installer may ask for credentials for package installation, `/etc/shells`,
or `chsh`. Open a new login shell after setup. If the Omarchy update replaced
components that require a reboot, the installer reports that recommendation but
does not reboot automatically.

## Work CLIs

kubectl and Google Cloud CLI are intentionally not installed. Their aliases and
Oh My Zsh plugins remain configured for machines where those tools are installed
manually.

## Rex Preferences (macOS)

Stow links `init.lua` for keybindings and actions. Rex stores its UI preferences
separately. From the repository root, run `_bin/rex-backup` after changing them.
Review the backup files in `rex/.config/rex/` before committing:

- `settings.json` contains `Workspace.*` preferences except for custom themes and
  local state excluded by `isPortable` in `_bin/rex-settings.swift`.
- `themes.json` contains the decoded custom themes. Keep theme IDs consistent
  with the selected themes in `settings.json` when editing by hand.
- `shortcuts.json` contains shortcuts recorded in Rex Settings, including the
  global Quick Terminal hotkey. If Rex has no shortcuts file, backup leaves any
  existing shortcut backup unchanged.

On another Mac, **quit Rex** and run `_bin/rex-restore` from Terminal or Ghostty,
then reopen Rex. Both commands use Swift from the Xcode Command Line Tools.
Restore replaces GUI shortcuts only if `shortcuts.json` is present. Older backups
leave them untouched. Restore rejects settings outside the same filter.
Saved themes replace themes with matching IDs; other themes, sessions, and server
connections are left alone. This is a filtered backup, not a full `defaults import`.

## Bat Theme

Build the Bat theme cache after the first installation:

```bash
bat cache --build
```
