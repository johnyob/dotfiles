{pkgs, ...}: {
  programs.nixvim.plugins = {
    treesitter = {
      enable = false;

      settings = {
        indent.enable = true;
        highlight.enable = true;
      };

      folding = false;
      grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars;
    };
  };
}
