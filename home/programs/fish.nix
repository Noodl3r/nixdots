{
  programs.man.generateCaches = false;

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting
      fish_add_path ~/.local/bin
      fish_add_path ~/.pi/agent/bin
      set -g fish_key_bindings fish_vi_key_bindings
      set -f fish_cursor_default block blink
      set -f fish_cursor_insert line blink
      set -f fish_cursor_replace_one underscore blink
      set -f fish_cursor_visual block
      set -gx EDITOR nvim
      set -gx VISUAL nvim
    '';
    shellAliases = {
      btw = "echo I use nixos btw";
      v = "nvim";
      rebuild = "sudo nixos-rebuild switch --flake ~/dotfiles --impure --no-reexec";
      check = "nix flake check ~/dotfiles --impure";
      lg = "lazygit";
      dl = "cd ~/Downloads && ls -hatrs";
      p = "direnv exec . pi";
    };
  };
}
