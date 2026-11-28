{config, ...}: let
  inherit (config.lib.nixvim) mkRaw;
in {
  programs.nixvim = {
    plugins = {
      cmp = {
        enable = true;

        settings = {
          sources = [
            {name = "git";}
            {name = "nvim_lsp";}
            # {name = "emoji";} cmp-emoji has an unfree license
            {
              name = "buffer";
              # Text from other open buffers can also be suggested
              option.get_bufnrs = mkRaw "vim.api.nvim_list_bufs";
            }
          ];

          window = {
            completion = {
              border = "solid";
            };
            documentation = {
              border = "solid";
            };
          };

          mapping = {
            "<C-Tab>" = "cmp.mapping(cmp.mapping.select_next_item(), {'i', 's'})";
            "<CR>" = "cmp.mapping.confirm({ select = true })";
            "<C-j>" = "cmp.mapping.select_next_item()";
            "<C-k>" = "cmp.mapping.select_prev_item()";
            "<C-e>" = "cmp.mapping.abort()";
            "<C-Space>" = "cmp.mapping.complete()";
          };
        };
      };

      cmp-nvim-lsp.enable = true;
      cmp-buffer.enable = true;

      lspkind = {
        enable = true;

        cmp.enable = true;
      };
    };
  };
}
