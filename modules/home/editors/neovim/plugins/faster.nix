{...}: {
  programs.nixvim = {
    plugins.faster = {
      enable = true;
      autoLoad = true;
      settings = {
        behaviours = {
          bigfile = {
            extra_patterns = [
              {
                # OCaml is super slow due to treesitter :/
                filesize = 0.02; # 20KB
                pattern = "*.ml";
              }
              {
                # OCaml is super slow due to treesitter :/
                filesize = 0.02; # 20KB
                pattern = "*.mli";
              }

              {
                filesize = 1.1;
                pattern = "*.md";
              }
              {
                pattern = "*.log";
              }
            ];
            features_disabled = [
              "lsp"
              "treesitter"
            ];
            filesize = 2;
            on = true;
            pattern = "*";
          };
          fastmacro = {
            features_disabled = [
              "lualine"
            ];
            on = true;
          };
        };
        features = {
          lsp = {
            defer = true;
            on = true;
          };
          treesitter = {
            defer = true;
            on = true;
          };
        };
      };
    };
  };
}
