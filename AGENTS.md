# Dotfiles

Personal NixOS config for two hosts, `multivac` and `minivac`, using flakes,
home-manager, and `nvf` (Neovim). `pi` is installed via the `pi` flake input.

## Layout
- `flake.nix` -- inputs and `mkHost`; builds `nixosConfigurations.multivac` and `.minivac`.
- `configuration.nix` -- system config; imports `hardware/<host>.nix` and `modules/nvf.nix`.
- `home.nix` -- home-manager entry point; imports `home/*.nix` and `home/programs/*.nix`.
- `home/files.nix` -- symlinks `scripts/` to `~/.local/bin` and `config/` to `~/.config` / `~/.vim`.
- `modules/` -- Neovim (`nvf.nix`, `keymaps.nix`, `plugins.nix`, `snippets.nix`, `lua/`).
- `doom/` -- Doom Emacs config.
- `scripts/` -- personal shell scripts (symlinked into `~/.local/bin`).
- `config/` -- static app configs symlinked by home-manager.

## Commands
- Rebuild: `rebuild-mini` (minivac) or `rebuild-multi` (multivac) -- fish aliases in `home/programs/fish.nix`.
- Check: `nix flake check ~/dotfiles`.
- Format Nix: `nixfmt <file>`; files should be nixfmt-clean.
- Validate shell scripts: `bash -n scripts/<name>`.
- Do not run `nixos-rebuild` unless the user asks; it needs sudo.

## Editing notes
- Prefer the matching home-manager module (`home/programs/<name>.nix`) over raw files in `config/`.
- Avoid reading `flake.lock`, `doom/logo.png`, and `config/firefox/userChrome.css` unless the task needs them (large/generated/binary).
- When changing a script, update its header usage comment; `scripts/hw` documents flags there.
