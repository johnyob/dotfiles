{...}: {
  homebrew = {
    enable = true;

    onActivation = {
      upgrade = true;
      autoUpdate = true;
    };

    casks = ["raycast" "arc"];
  };
}
