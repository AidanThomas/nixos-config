{
  config,
  settings,
  lib,
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}: let
  defaultWallpaper = "${config.home.homeDirectory}/.wallpapers/sakura-lake.png";
in {
  imports = [
    inputs.hyprland-config.homeManagerModules.default
    ../programs/quickshell.nix
    # ./statusbars/${settings.usr.display.statusbar}.nix

    ../programs/hyprlock.nix
    ../programs/rofi.nix

    ../services/swayosd.nix
  ];

  services.awww.enable = true;

  # Waypaper updates its configuration when a wallpaper is selected, so seed
  # a writable config on first activation.
  home.activation.initializeWaypaper = lib.hm.dag.entryAfter ["writeBoundary"] ''
    configFile=${lib.escapeShellArg "${config.xdg.configHome}/waypaper/config.ini"}
    if [ ! -e "$configFile" ]; then
      run mkdir -p "$(dirname "$configFile")"
      run install -m 600 ${pkgs.writeText "waypaper-config.ini" ''
      [Settings]
      backend = awww
      folder = ~/.wallpapers
      monitors = All
      wallpaper = ${defaultWallpaper}
      swww_transition_type = fade
      swww_transition_duration = 2
    ''} "$configFile"
    fi
  '';

  systemd.user.services.awww.Service.ExecStartPost = let
    awww = "${config.services.awww.package}/bin/awww";
    initializeWallpaper = pkgs.writeShellScript "initialize-wallpaper" ''
      # Wait for the daemon to discover the outputs and load its cached images.
      for attempt in {1..50}; do
        if outputs=$(${awww} query --json 2>/dev/null) &&
           echo "$outputs" | ${pkgs.jq}/bin/jq -e '[.[][]] | length > 0' >/dev/null; then
          break
        fi
        sleep 0.2
      done

      # Seed outputs without a cached wallpaper with the existing default.
      echo "$outputs" | ${pkgs.jq}/bin/jq -r '.[][] | select(.displaying | has("color")) | .name' |
        while IFS= read -r monitor; do
          ${awww} img --outputs "$monitor" --transition-type none "${defaultWallpaper}"
        done
    '';
  in "${initializeWallpaper}";

  my.hyprland.mode =
    if settings.name == "laptop"
    then "pinned"
    else "local";

  wayland.windowManager.hyprland = {
    extraConfig = ''
      hl.config({ input = { sensitivity = ${builtins.toJSON settings.usr.display.pointerSensitivity} } })
      ${settings.usr.display.hyprlandExtraConfig or ""}
    '';
  };

  home.packages = [
    pkgs.wl-clipboard
    pkgs.grim
    pkgs.slurp
    pkgs.egl-wayland
    pkgs.spotify-cli-linux
    pkgs.waypaper
    pkgs-unstable.hyprshutdown
  ];

  home.sessionVariables.NIXOS_OZONE_WL = "1";
}
