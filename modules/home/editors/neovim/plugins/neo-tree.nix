{...}: {
  programs.nixvim = {
    plugins.neo-tree = {
      enable = true;
      settings = {
        sources = [
          "filesystem"
          "buffers"
          "git_status"
        ];

        filesystem = {
          bind_to_cwd = false;
          follow_current_file.enabled = true;
          filtered_items = {
            visible = true;
            hide_dotfiles = false;
          };
        };
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Neotree toggle<CR>";
        options.desc = "Toggle Neo-tree";
      }
    ];
  };
}
