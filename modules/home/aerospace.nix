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
  macWorkspaces = map toString (lib.range 1 5);
  odysseyWorkspaces = map toString (lib.range 6 10);
  workspaces = macWorkspaces ++ odysseyWorkspaces;

  # Capture the workspace before Kitty can focus an existing window.
  newTerminal = pkgs.writeShellScript "new-terminal" ''
    workspace=$(${aerospace} list-workspaces --focused) || exit 1
    exec ${kitty} --single-instance --directory "$HOME" ${terminalShell} "$workspace"
  '';

  # Kitty supplies the macOS window ID. AeroSpace may still be registering it.
  terminalShell = pkgs.writeShellScript "terminal-shell" ''
    for attempt in {1..20}; do
      ${aerospace} move-node-to-workspace --window-id "$WINDOWID" \
        --focus-follows-window "$1" 2>/dev/null && break
      sleep 0.05
    done
    exec "$SHELL" -l
  '';

  # Ignore repeats until Q (key code 12) is released. Check the HID state
  # because skhd consumes the key-down before it reaches the session.
  closeChromeWindow = pkgs.writeShellScript "close-chrome-window" ''
    lock="$HOME/Library/Caches/skhd-chrome-q.lock"
    /usr/bin/shlock -p $$ -f "$lock" || exit 0
    trap 'rm -f "$lock"' EXIT
    read -r app id < <(${aerospace} list-windows --focused --format '%{app-bundle-id} %{window-id}')
    [[ "$app" == com.google.Chrome ]] || exit 0
    /usr/bin/osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); while ($.CGEventSourceKeyState(1, 12)) delay(0.03)' || exit 1
    ${aerospace} close --window-id "$id"
  '';

  # The persistent workspaces tell us which ranges live on this display.
  # With only one display connected both ranges are available.
  newWorkspace = pkgs.writeShellScript "new-workspace" ''
    set -eu
    localWorkspaces=$(${aerospace} list-workspaces --monitor focused)
    occupied=$(${aerospace} list-workspaces --monitor focused --empty no)
    current=$(${aerospace} list-workspaces --focused)

    candidates=()
    if grep -Fxq 1 <<< "$localWorkspaces"; then
      candidates+=(${lib.concatStringsSep " " macWorkspaces})
    fi
    if grep -Fxq 6 <<< "$localWorkspaces"; then
      candidates+=(${lib.concatStringsSep " " odysseyWorkspaces})
    fi
    for workspace in "''${candidates[@]}"; do
      if [[ "$workspace" != "$current" ]] && ! grep -Fxq "$workspace" <<< "$occupied"; then
        exec ${aerospace} workspace "$workspace"
      fi
    done
  '';
  directions = {
    h = "left";
    j = "down";
    k = "up";
    l = "right";
  };

  # Use the same AeroSpace commands inside and outside Kitty.
  aerospaceBindings =
    lib.mapAttrs (_: dir: "focus ${dir}") directions
    // lib.mapAttrs' (key: dir: lib.nameValuePair "shift+${key}" "move ${dir}") directions
    // lib.mergeAttrsList (map (n: let
        key =
          if n == "10"
          then "0"
          else n;
      in {
        "${key}" = "workspace ${n}";
        "shift+${key}" = "move-node-to-workspace ${n}";
      })
      workspaces)
    // {
      tab = "workspace-back-and-forth";
      "ctrl+tab" = "move-node-to-monitor --wrap-around --focus-follows-window next";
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

  bindings =
    lib.mapAttrs (_: command: "${aerospace} ${command}") aerospaceBindings
    // {
      "shift+tab" = newWorkspace;
      n = "/usr/bin/open -n -b com.google.Chrome --args --new-window chrome://newtab/";
    };

  resize = {
    h = "resize width -50";
    j = "resize height -50";
    k = "resize height +50";
    l = "resize width +50";
  };

  # skhd needs virtual key codes for punctuation.
  skhdBinding = shortcut: command: let
    parts = lib.splitString "+" shortcut;
    key = lib.last parts;
    modifiers = lib.concatStringsSep " + " ([mod] ++ lib.init parts);
    codes = {
      minus = "0x1B";
      backslash = "0x2A";
      equal = "0x18";
    };
    chord = "${modifiers} - ${codes.${key} or key}";
  in
    if shortcut == "f"
    then ''
      ${chord} [
        "Google Chrome" ~
        * : ${command}
      ]''
    else "${chord} : ${command}";

  kittyAction = command: "launch --type=background ${command}";
in {
  programs.aerospace = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = lib.mkDefault true;
    launchd.enable = true;

    settings = {
      config-version = 2;
      persistent-workspaces = ["1" "6"];
      workspace-to-monitor-force-assignment =
        lib.genAttrs macWorkspaces (_: ["built-in" "main"])
        // lib.genAttrs odysseyWorkspaces (_: ["odyssey" "main"]);
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";

      # Follow workspace focus across displays without disturbing the pointer
      # when it's already on the target display.
      on-focused-monitor-changed = ["move-mouse monitor-lazy-center"];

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

      ${mod} - return : ${newTerminal}
      ${mod} - q [
        "Google Chrome" : ${closeChromeWindow}
        * ~
      ]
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
        "cmd+enter" = kittyAction newTerminal;
        # Tiled windows share a Kitty process. Quit would close all of them.
        "cmd+q" = "close_os_window";
      };

    extraConfig = ''
      map --new-mode=resize cmd+r
      ${lib.concatStringsSep "\n" (lib.mapAttrsToList (key: command: "map --mode=resize ${key} ${kittyAction "${aerospace} ${command}"}") resize)}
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
