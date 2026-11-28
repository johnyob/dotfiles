{pkgs, ...}: {
  home.stateVersion = "24.05";
  home.packages = with pkgs; [claude-code codex];

  # TODO: Home manager config options here

  programs.texlive = {
    enable = true;
    extraPackages = tpkgs: {
      inherit
        (tpkgs)
        scheme-full
        # collection-latex
        # collection-latexrecommended
        # collection-latexextra
        # collection-luatex
        # collection-fontsrecommended
        # collection-fontsextra
        # dvisvgm
        # bussproofs
        ;
    };
  };
}
