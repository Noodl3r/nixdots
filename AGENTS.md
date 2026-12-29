# Dotfiles

Personal NixOS config for two hosts, `multivac` and `minivac`, using flakes,
home-manager, and `nvf` (Neovim). `pi` is installed via the `pi` flake input.

## Layout
- `flake.nix` -- inputs and `mkHost`; builds `nixosConfigurations.multivac` and `.minivac`.
- `configuration.nix` -- system config; imports the machine-local `/etc/nixos/hardware-configuration.nix` and `modules/nvf.nix`. Hardware configuration is not stored in this repo.
- `home.nix` -- home-manager entry point; imports `home/*.nix` and `home/programs/*.nix`.
- `home/files.nix` -- symlinks `scripts/` to `~/.local/bin` and `config/` to `~/.config` / `~/.vim`.
- `modules/` -- Neovim (`nvf.nix`, `keymaps.nix`, `plugins.nix`, `snippets.nix`, `lua/`).
- `flake-modules/` -- flake-parts modules auto-imported by the root `flake.nix`:
`emacs.nix` exports the Emacs Home Manager module and `hosts.nix` defines the
NixOS hosts. Add a new `*.nix` file here to add another flake aspect.
- `emacs/` -- reusable Doom Emacs subflake (`flake.nix`, `module.nix`,
auto-imported `emacs/modules/`) with the Doom config in `emacs/doom/`.
Importable as `homeModules.emacs` from either the root flake or `emacs/`
(`?dir=emacs`).
- `scripts/` -- personal shell scripts (symlinked into `~/.local/bin`).
- `config/` -- static app configs symlinked by home-manager.

## Commands
- Rebuild: `rebuild` -- fish alias in `home/programs/fish.nix`; uses the current hostname to select the flake output.
- Check: `nix flake check ~/dotfiles --impure`.
- Format Nix: `nixfmt <file>`; files should be nixfmt-clean.
- Validate shell scripts: `bash -n scripts/<name>`.
- Do not run `nixos-rebuild` unless the user asks; it needs sudo.

## Editors
- Neovim (`modules/nvf.nix`) is the fast terminal-first editor; keep it lightweight.
- Doom Emacs (`emacs/doom/`) is kept for Magit/Forge, Org, mu4e, PDF, Lean, and `compile`/`recompile`.
- Prefer optimizing Doom (daemon, module trimming, profiling) over porting Magit/Org/mu4e into Neovim.
- In Doom, `SPC o i` runs `+pi/toggle`, which starts or toggles the current project's `pilish` session (`pilish` is declared in `emacs/doom/packages.el`). Pilish is a native Emacs frontend for Pi: one session per project directory, Markdown chat + normal Emacs prompt buffer, Evil support, and windows named `*pilish-chat:<dir>*` / `*pilish-input:<dir>*` so the working directory is visible. The session is shown in a half-width pane right of the current window instead of taking over the frame.
- Doom uses `bash` for internal shell commands and `fish` for interactive/vterm shells.

## Editing notes
- Prefer the matching home-manager module (`home/programs/<name>.nix`) over raw files in `config/`.
- Avoid reading `flake.lock`, `emacs/doom/logo.png`, and `config/firefox/userChrome.css` unless the task needs them (large/generated/binary).
- When changing a script, update its header usage comment; `scripts/hw` documents flags there.
