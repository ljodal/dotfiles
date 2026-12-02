# dotfiles

Config for zsh, git and neovim on macOS.

## Setup

Install [Homebrew](https://brew.sh), then:

```bash
git clone https://github.com/ljodal/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
brew bundle
./install.sh
```

`install.sh` symlinks every file in `home/` to the same path in `$HOME`.
Run it again after adding a file.

## Notes

- If zsh complains about "insecure directories" on startup, remove the group
  write permission homebrew sets: `chmod go-w /opt/homebrew/share` and
  `chmod -R go-w /opt/homebrew/share/zsh`. `compaudit` lists what is left.
- Neovim 0.11 or later is required. Plugins are installed by lazy.nvim on
  first start.
- Language servers are not installed automatically. `clangd` and
  `sourcekit-lsp` come with Xcode, `rust-analyzer` with rustup, and `pylsp`
  (with `pylsp-mypy`) is expected in the virtualenv of each Python project. Servers that are not
  on `PATH` are skipped.
- `Nord.terminal` is the Terminal.app profile from
  [nordtheme/terminal-app](https://github.com/nordtheme/terminal-app). Run
  `open Nord.terminal` to import it, then make it the default and set the font
  to "MesloLGS Nerd Font Mono" in Terminal → Settings → Profiles.
- The SSH key lives in the Secure Enclave and cannot be copied from another
  Mac. Create a new key on each machine, export the handle to
  `~/.ssh/id_ecdsa_sk_rk_ssh` and add the public key to GitHub.
- `install-esp-idf <version>` checks out an ESP-IDF release with its tools in
  `/opt/esp/<version>` (or `$ESP_ROOT`). The directory must exist and be
  writable: `sudo mkdir /opt/esp && sudo chown $USER /opt/esp`.
