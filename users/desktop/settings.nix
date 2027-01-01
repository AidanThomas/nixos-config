let
  main = {
    name = "DP-1";
    mode = "2560x1440@165.00Hz";
    primary = true;
  };
  portrait = {
    name = "DP-3";
    role = "right-vertical";
    mode = "2560x1440@165.00Hz";
    position = "right";
    vertical = true;
  };
in {
  sys = {
    stateVersion = "24.05";
    autoLogin = true;
    allowedTCPPorts = [3000];
    importFiles = [
      ./extra/nixos.nix
      ../profiles/vm-test.nix
    ];
  };
  usr.stateVersion = "24.05";
  usr.cursorSize = 36;
  usr.display = {
    pointerSensitivity = -0.8;
    monitors = [main portrait];
    hyprlandExtraConfig = import ./extra/hyprland-extra.nix {inherit main portrait;};
  };
  home.importFiles = [
    ./scripts/position_monitors.nix
    ./scripts/set_wallpaper.nix
    ./extra/home.nix
  ];
}
