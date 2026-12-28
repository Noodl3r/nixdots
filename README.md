# NixOS Config

This is my NixOS config! It uses flakes and currently directly configures most
programs via their default scripting languages, but that may change later as I
have more time.

See `AGENTS.md` for the repository layout and common commands.

You'll notice that there are some references to a script that generates
environments. That's on a different repo!

## Reusing the Emacs config

The Doom Emacs setup is a self-contained subflake under `emacs/`:

```nix
inputs.emacs.url = "github:Noodl3/dotfiles?dir=emacs";

# In your home-manager modules:
modules = [ inputs.emacs.homeModules.default ];
```

It can also be run standalone from that subflake:

```sh
nix run github:Noodl3/dotfiles?dir=emacs
```

The root flake re-exports the same module as `homeModules.emacs`.
