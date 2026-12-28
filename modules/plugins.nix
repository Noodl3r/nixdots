{
  nixneovimplugins,
  pkgs,
  ...
}:
{
  neogen-danymat = {
    package = nixneovimplugins.packages.${pkgs.stdenv.hostPlatform.system}.neogen-danymat;
    setupModule = "neogen";
    setupOpts = {
      snippet_engine = "luasnip";
    };
  };
  tiny-code-action-nvim-rachartier = {
    package =
      nixneovimplugins.packages.${pkgs.stdenv.hostPlatform.system}.tiny-code-action-nvim-rachartier;
    setupModule = "tiny-code-action";
    setupOpts = {
      dependencies = "nvim-telescope/telescope.nvim";
      picker = "telescope";
      event = "LspAttach";
      opts.backend = "vim";
    };
  };
}
