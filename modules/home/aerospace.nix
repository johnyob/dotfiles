{
  config,
  lib,
  pkgs,
  ...
}: let
  # The Glove80 System thumb key sends left Command.
  mod = "lcmd";
  aerospace = lib.getExe config.programs.aerospace.package;
  kitty = lib.getExe config.programs.kitty.package;
  workspaces = map toString (lib.range 1 9);
  directions = {
    h = "left";
    j = "down";
    k = "up";
    l = "right";
  };

  # Use the same AeroSpace commands inside and outside Kitty.
  bindings =
    lib.mapAttrs (_: dir: "focus ${dir}") directions
    // lib.mapAttrs' (key: dir: lib.nameValuePair "shift+${key}" "move ${dir}") directions
    // lib.mergeAttrsList (map (n: {
        "${n}" = "workspace ${n}";
        "shift+${n}" = "move-node-to-workspace ${n}";
      })
      workspaces)
    // {
      tab = "workspace-back-and-forth";
      "shift+tab" = "move-workspace-to-monitor --wrap-around next";
      # Match Neovim's dividers. Minus stacks windows, pipe puts them side by side.
      minus = "split vertical";
      "shift+backslash" = "split horizontal";
      e = "layout tiles horizontal vertical";
      w = "layout accordion horizontal vertical";
      f = "fullscreen";
      "shift+space" = "layout floating tiling";
      equal = "balance-sizes";
      "shift+r" = "flatten-workspace-tree";
    };

  resize = {
    h = "resize width -50";
    j = "resize height -50";
    k = "resize height +50";
    l = "resize width +50";
  };

  # skhd needs virtual key codes for punctuation.
  skhdBinding = shortcut: command: let
    key = lib.removePrefix "shift+" shortcut;
    shift = lib.optionalString (lib.hasPrefix "shift+" shortcut) " + shift";
    codes = {
      minus = "0x1B";
      backslash = "0x2A";
      equal = "0x18";
    };
  in "${mod}${shift} - ${codes.${key} or key} : ${aerospace} ${command}";

  kittyAction = command: "launch --type=background ${aerospace} ${command}";
in {
  programs.aerospace = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = lib.mkDefault true;
    launchd.enable = true;

    settings = {
      config-version = 2;
      persistent-workspaces = workspaces;
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";

      # Preserve explicit i3-style splits until the next window arrives.
      enable-normalization-flatten-containers = false;
      enable-normalization-opposite-orientation-for-nested-containers = false;

      gaps.inner = {
        horizontal = 6;
        vertical = 6;
      };

      on-window-detected = [
        {
          "if".app-id = "com.raycast.macos";
          run = "layout floating";
        }
      ];

      mode.main.binding = {};
      mode.resize.binding =
        resize
        // {
          esc = "mode main";
          enter = "mode main";
        };
    };
  };

  # skhd watches the resolved store path and misses Home Manager symlink swaps.
  launchd.agents.skhd.restartTriggers = lib.mkIf config.services.skhd.enable [
    config.xdg.configFile."skhd/skhdrc".source
  ];

  # Let the same thumb key reach macOS shortcuts in apps mode.
  services.skhd = lib.mkIf config.programs.aerospace.enable {
    enable = true;
    errorLogFile = "${config.home.homeDirectory}/Library/Logs/skhd.err.log";
    outLogFile = "${config.home.homeDirectory}/Library/Logs/skhd.out.log";

    config = ''
      :: apps
      ${mod} - escape ; apps
      apps < ${mod} - escape ; default

      ${mod} - return : ${kitty} --single-instance --directory "$HOME"
      ${mod} - r : ${aerospace} mode resize
      ${lib.concatStringsSep "\n" (lib.mapAttrsToList skhdBinding bindings)}
    '';
  };

  # Secure Keyboard Entry keeps global hotkeys from reaching skhd. Handle them
  # in Kitty itself, before they can hide the app or reach a terminal program.
  programs.kitty = lib.mkIf config.programs.aerospace.enable {
    keybindings =
      lib.mapAttrs' (key: command: lib.nameValuePair "cmd+${key}" (kittyAction command)) bindings
      // {
        "cmd+enter" = "new_os_window";
        # Tiled windows share a Kitty process. Quit would close all of them.
        "cmd+q" = "close_os_window";
      };

    extraConfig = ''
      map --new-mode=resize cmd+r
      ${lib.concatStringsSep "\n" (lib.mapAttrsToList (key: command: "map --mode=resize ${key} ${kittyAction command}") resize)}
      map --mode=resize escape pop_keyboard_mode
      map --mode=resize enter pop_keyboard_mode

      map --new-mode=apps --on-unknown=passthrough cmd+escape
      map --mode=apps cmd+escape pop_keyboard_mode
      map --mode=apps cmd+c copy_or_noop
      map --mode=apps cmd+v paste_from_clipboard
      map --mode=apps cmd+q close_os_window
      map --mode=apps cmd+w close_tab
      map --mode=apps cmd+f search_scrollback
      map --mode=apps cmd+minus change_font_size all -2.0
      map --mode=apps cmd+equal change_font_size all +2.0
    '';
  };
}
