{...}: {
  programs.nixvim = {
    plugins = {
      lsp.servers.rust_analyzer = {
        enable = true;
        packageFallback = true;
      };
      crates.enable = true;
    };
  };
}
