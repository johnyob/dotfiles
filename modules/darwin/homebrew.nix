{...}: {
  homebrew = {
    enable = true;

    onActivation = {
      upgrade = true;
      autoUpdate = true;
    };

    casks = [
      "google-chrome"
      "raycast"
    ];
  };
}
