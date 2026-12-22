{
  lib,
  pkgs,
  ...
}: {
  home.stateVersion = "24.05";
  home.packages = with pkgs; [claude-code codex];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings =
      lib.mapAttrs (_: key: {
        IdentityFile = "~/.ssh/${key}";
        IdentitiesOnly = true;
        AddKeysToAgent = true;
        IgnoreUnknown = "UseKeychain";
        UseKeychain = true;
      }) {
        "github.com" = "id_github";
        "gitlab.com" = "id_gitlab";
        "gitlab.inria.fr" = "id_inria_gitlab";
      }
      // {
        "*" = {
          ControlPath = "~/.ssh/master-%r@%n:%p";
          UserKnownHostsFile = "~/.ssh/known_hosts";
        };
      };
  };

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
