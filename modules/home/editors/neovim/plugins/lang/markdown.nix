{...}: {
  programs.nixvim = {
    plugins = {
      img-clip.enable = true;
      render-markdown.enable = true;
    };
  };
}
