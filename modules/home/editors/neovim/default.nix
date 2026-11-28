{pkgs, ...}: {
  home.packages = with pkgs; [
    ripgrep
    texpresso
  ];

  programs.nixvim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    enableMan = false;

    nixpkgs.config.allowUnfree = true;

    plugins = {
      texpresso.enable = true;
    };

    autoCmd = [
      {
        event = "VimEnter";
        command = "set nofoldenable";
        desc = "Unfold All";
      }
    ];
  };
}
