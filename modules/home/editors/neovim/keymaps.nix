let
  visual = [
    {
      mode = "v";
      key = "K";
      action = ":m '>+1<CR>gv=gv";
      options.desc = "Move selected line down";
    }
    {
      mode = "v";
      key = "J";
      action = ":m '<-2<CR>gv=gv";
      options.desc = "Move selected line up";
    }
    {
      mode = "v";
      key = ">";
      action = ">gv";
      options.desc = "Indent selected lines";
    }
    {
      mode = "v";
      key = "<";
      action = "<gv";
      options.desc = "Unindent selected lines";
    }
    {
      mode = "v";
      key = "<TAB>";
      action = ">gv";
      options.desc = "Indent selected lines with tab";
    }
    {
      mode = "v";
      key = "<S-TAB>";
      action = "<gv";
      options.desc = "Unindent selected lines with tab";
    }
  ];

  normal = [
    {
      mode = "n";
      key = "<leader>s";
      action = ":w<CR>";
      options.desc = "Save file";
    }
    {
      mode = "n";
      key = "<C-s>";
      action = ":w<CR>";
      options.desc = "Save file with Ctrl+s";
    }
    {
      mode = "n";
      key = "H";
      action = "^";
      options.desc = "Jump to start of line (first character)";
    }
    {
      mode = "n";
      key = "L";
      action = "$";
      options.desc = "Jump to end of line";
    }
  ];

  window = key: action: desc: {
    mode = "n";
    key = "<leader>w${key}";
    action = "<C-w>${action}";
    options = {
      inherit desc;
      silent = true;
    };
  };

  windows = [
    (window "w" "p" "Previous window")
    (window "d" "c" "Close window")
    (window "-" "s" "Split below")
    (window "|" "v" "Split right")
    (window "s" "s" "Split below")
    (window "v" "v" "Split right")
    (window "<Left>" "5<" "Decrease width")
    (window "<Right>" "5>" "Increase width")
    (window "<Down>" "2-" "Decrease height")
    (window "<Up>" "2+" "Increase height")
    (window "=" "=" "Equalize sizes")
    (window "o" "o" "Close other windows")
    (window "H" "H" "Move window left")
    (window "J" "J" "Move window down")
    (window "K" "K" "Move window up")
    (window "L" "L" "Move window right")
  ];

  focus = key: direction: {
    mode = "n";
    key = "<C-${key}>";
    action = "<C-w>${key}";
    options = {
      silent = true;
      desc = "Focus window ${direction}";
    };
  };

  navigation = [
    (focus "h" "left")
    (focus "j" "below")
    (focus "k" "above")
    (focus "l" "right")
  ];

  group = key: name: {
    __unkeyed = "<leader>${key}";
    group = name;
  };
in {
  programs.nixvim = {
    globals.mapleader = " ";

    keymaps = visual ++ normal ++ windows ++ navigation;

    plugins.which-key = {
      enable = true;
      settings.spec = [
        (group "b" "Buffers")
        (group "f" "Find")
        (group "t" "Terminals")
        (group "w" "Windows")
      ];
    };
  };
}
