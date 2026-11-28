{pkgs, ...}: {
  home.packages = with pkgs; [
    texpresso
  ];

  programs.nixvim = {
    plugins = {
      texpresso.enable = true;
    };
  };
}
