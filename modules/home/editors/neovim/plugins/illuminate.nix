{...}: {
  programs.nixvim = {
    plugins.illuminate = {
      enable = true;
      settings = {
        under_cursor = true; # Highlight under the cursor
        providers = ["treesitter" "regex"];
        filetypes_denylist = [
          # TODO: Add filetypes to denylist
        ];
      };
    };
  };
}
