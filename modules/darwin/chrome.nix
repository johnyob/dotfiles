{lib, ...}: let
  # Chrome Web Store IDs. Users can disable normally installed extensions.
  extensions = [
    "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
    "ghbmnnjooekpmoecnnnilnnbdlolhkhi" # Google Docs Offline
  ];

  policies = {
    ExtensionSettings = lib.genAttrs extensions (_: {
      installation_mode = "normal_installed";
      update_url = "https://clients2.google.com/service/update2/crx";
    });
  };
in {
  # Recommended defaults can be overridden in each Chrome profile.
  system.defaults.CustomUserPreferences."com.google.Chrome" = {
    BookmarkBarEnabled = true;
    ShowHomeButton = false;
    RestoreOnStartup = 1; # Continue where you left off.

    # Left Command belongs to AeroSpace. Keep these shortcuts local to Chrome.
    NSUserKeyEquivalents = {
      "Select Previous Tab" = "^$h";
      "Select Next Tab" = "^$l";
      "Close Tab" = "^$w";
    };
  };

  # Chrome requires managed preferences for extension settings. Keep the
  # identifiers stable so macOS replaces the profile when it is reinstalled.
  environment.etc."chrome.mobileconfig".text = lib.generators.toPlist {escape = true;} {
    PayloadType = "Configuration";
    PayloadVersion = 1;
    PayloadScope = "User";
    PayloadIdentifier = "io.github.johnyob.dotfiles.chrome";
    PayloadUUID = "95B5ABEC-D1A2-4042-9EE1-803A6F126922";
    PayloadDisplayName = "Dotfiles – Google Chrome";
    PayloadDescription = "Manage extensions in this user's Chrome profiles.";
    PayloadContent = [
      {
        PayloadType = "com.apple.ManagedClient.preferences";
        PayloadVersion = 1;
        PayloadIdentifier = "io.github.johnyob.dotfiles.chrome.preferences";
        PayloadUUID = "22A786B4-F078-4E2D-88B1-2083E8F653BD";
        PayloadDisplayName = "Chrome extensions";
        PayloadContent."com.google.Chrome".Forced = [
          {mcx_preference_settings = policies;}
        ];
      }
    ];
  };
}
