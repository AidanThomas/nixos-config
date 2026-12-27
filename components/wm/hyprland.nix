{
  config,
  settings,
  lib,
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
  defaultWallpaper = "${config.home.homeDirectory}/.wallpapers/sakura-lake.png";
  hyprland = inputs.hyprland.packages.${system}.hyprland.override {
    glaze-hyprland = pkgs.glaze;
  };
  hyprlandPlugins = pkgs.hyprlandPlugins.override {inherit hyprland;};
  hyprglass = hyprlandPlugins.mkHyprlandPlugin {
    pluginName = "hyprglass";
    version = "unstable-${inputs.hyprglass.shortRev or "unknown"}";
    src = inputs.hyprglass;

    installPhase = ''
      runHook preInstall
      install -Dm755 hyprglass.so "$out/lib/libhyprglass.so"
      runHook postInstall
    '';

    meta = {
      description = "Liquid Glass window decoration effect for Hyprland";
      homepage = "https://github.com/hyprnux/hyprglass";
      license = pkgs.lib.licenses.bsd3;
      platforms = pkgs.lib.platforms.linux;
    };
  };

  quickshellWithLottie = pkgs.symlinkJoin {
    name = "quickshell-with-lottie";
    paths = [pkgs-unstable.quickshell];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = let
      qtlottie = pkgs-unstable.kdePackages.qtlottie;
    in ''
      for executable in quickshell qs; do
        wrapProgram "$out/bin/$executable" \
          --prefix NIXPKGS_QT6_QML_IMPORT_PATH : "${qtlottie}/lib/qt-6/qml" \
          --prefix QT_PLUGIN_PATH : "${qtlottie}/lib/qt-6/plugins"
      done
    '';
  };
in {
  imports = [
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

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    package = hyprland;
    portalPackage = inputs.hyprland.packages.${system}.xdg-desktop-portal-hyprland;
    xwayland.enable = true;
    extraConfig = ''
      -- Keep plugin loading in the Nix-generated entry point so the store path
      -- is retained in the Home Manager closure. Loading causes Hyprland to
      -- re-evaluate the config, at which point its Lua API is available.
      hl.plugin.load("${hyprglass}/lib/libhyprglass.so")
      dofile("${config.home.homeDirectory}/dev/AidanThomas/hyprland-config/hyprland.lua")
      hl.config({ input = { sensitivity = ${builtins.toJSON settings.usr.display.pointerSensitivity} } })
      ${settings.usr.display.hyprlandExtraConfig or ""}
    '';
  };

  xdg.dataFile."hypr/stubs".source = "${hyprland}/share/hypr/stubs";

  xdg.configFile."hypr/lua".source =
    config.lib.file.mkOutOfStoreSymlink
    "${config.home.homeDirectory}/dev/AidanThomas/hyprland-config/lua";

  home.packages = [
    quickshellWithLottie
    pkgs.wl-clipboard
    pkgs.grim
    pkgs.slurp
    pkgs.egl-wayland
    pkgs.spotify-cli-linux
    pkgs.hyprshot
    pkgs.playerctl
    pkgs.cava
    pkgs.waypaper
    pkgs-unstable.hyprshutdown
  ];

  home.sessionVariables.NIXOS_OZONE_WL = "1";
}
