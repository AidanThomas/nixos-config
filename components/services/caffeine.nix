{config, pkgs, ...}: {
  services.caffeine.enable = true;

  home.packages = [
    (pkgs.runCommand "caffeine-tray-icons" {} ''
      mkdir -p "$out/share/pixmaps"

      for state in empty full; do
        ln -s \
          "${config.services.caffeine.package}/share/icons/hicolor/scalable/status/caffeine-cup-$state.svg" \
          "$out/share/pixmaps/caffeine-cup-$state.svg"
      done
    '')
  ];
}
