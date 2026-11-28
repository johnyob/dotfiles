{...}: {
  programs.nixvim = {
    plugins = {
      typst-vim.enable = true;
    };
  };
}
