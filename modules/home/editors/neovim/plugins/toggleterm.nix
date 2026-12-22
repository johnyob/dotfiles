let
  terminal = key: command: desc: {
    mode = "n";
    key = "<leader>t${key}";
    action = "<cmd>${command}<CR>";
    options = {
      inherit desc;
      silent = true;
    };
  };
in {
  programs.nixvim = {
    plugins.toggleterm = {
      enable = true;
      settings = {
        # Toggle the visible shells together, or prefix with a terminal number.
        open_mapping = "[[<C-\\>]]";
        insert_mappings = false;
        persist_mode = false;
        direction = "horizontal";
        size = ''
          function(term)
            if term.direction == "vertical" then
              return math.floor(vim.o.columns * 0.4)
            end
            return math.floor(vim.o.lines * 0.3)
          end
        '';
        float_opts.border = "rounded";

        # Keep navigation local to ToggleTerm so other terminal UIs keep their keys.
        on_create = ''
          function(term)
            for _, key in ipairs({ "h", "j", "k", "l" }) do
              vim.keymap.set("t", "<C-" .. key .. ">", [[<C-\><C-n><C-w>]] .. key, {
                buffer = term.bufnr,
                desc = "Focus adjacent window",
              })
            end
          end
        '';
      };
    };

    keymaps = [
      (terminal "t" "ToggleTerm" "Toggle terminals")
      (terminal "h" "ToggleTerm direction=horizontal" "Toggle terminal below")
      (terminal "v" "ToggleTerm direction=vertical" "Toggle terminal on the right")
      (terminal "f" "ToggleTerm direction=float" "Toggle floating terminal")
      (terminal "n" "TermNew" "New terminal")
      (terminal "d" "TermNew dir=%:p:h" "New terminal in file directory")
      (terminal "s" "TermSelect" "Select terminal")
      (terminal "r" "ToggleTermSetName" "Rename terminal")
      {
        mode = "t";
        key = "<Esc>";
        action = "<C-\\><C-n>";
        options.desc = "Terminal normal mode";
      }
    ];
  };
}
