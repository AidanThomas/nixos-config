{
  config,
  lib,
  pkgs,
  settings,
  ...
}: let
  monitors =
    settings.usr.display.monitors or [
      {
        name = "";
        primary = true;
      }
    ];
  primaryMonitor = (lib.findFirst (monitor: monitor.primary or false) {name = "";} monitors).name;
  defaultWallpaper = "${config.home.homeDirectory}/.wallpapers/sakura-lake.png";
  fontFamily = "RobotoMono Nerd Font Propo";

  wallpaperFor = pkgs.writeShellScript "hyprlock-wallpaper" ''
    if outputs=$(${pkgs.coreutils}/bin/timeout 1s ${config.services.awww.package}/bin/awww query --json 2>/dev/null); then
      wallpaper=$(printf '%s' "$outputs" | ${pkgs.jq}/bin/jq -r --arg monitor "$1" '
        [.[][] | select(($monitor == "" or .name == $monitor) and (.displaying | has("image"))) | .displaying.image]
        | first // empty
      ')
      if [ -f "$wallpaper" ]; then
        printf '%s\n' "$wallpaper"
      fi
    fi
  '';

  watermark =
    pkgs.runCommand "hyprlock-nix-watermark.png" {
      nativeBuildInputs = [pkgs.imagemagick];
    } ''
      magick "${pkgs.nixos-icons}/share/icons/hicolor/512x512/apps/nix-snowflake.png" \
        -alpha on -channel A -evaluate multiply 0.16 +channel "PNG32:$out"
    '';
in {
  programs.hyprlock = {
    enable = true;

    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
        immediate_render = true;
      };

      animations = {
        enabled = true;
      };

      # The lock is visible immediately even before awww has started.
      background =
        map (monitor: {
          monitor = monitor.name;
          path = defaultWallpaper;
          color = "rgba(080c15ff)";
          blur_passes = 3;
          blur_size = 16;
          brightness = 1.0;
          contrast = 1.0;
          vibrancy = 0.0;
          vibrancy_darkness = 0.0;
          noise = 0.0;
          reload_time = 2;
          reload_cmd = "${wallpaperFor} ${lib.escapeShellArg monitor.name}";
        })
        monitors;

      image = [
        {
          monitor = primaryMonitor;
          path = "${watermark}";
          size =
            if settings.name == "desktop"
            then 1050
            else 600;
          rounding = 0;
          border_size = 0;
          position = "0, 0";
          halign = "center";
          valign = "center";
          zindex = 0;
        }
      ];

      label = [
        {
          monitor = primaryMonitor;
          text = "cmd[update:1000] date '+<span weight=\"bold\">%H</span><span weight=\"light\">%M</span>'";
          font_size = 96;
          font_family = fontFamily;
          color = "rgba(f5f7ffff)";
          position = "0, 180";
          halign = "center";
          valign = "center";
          zindex = 1;
        }

        {
          monitor = primaryMonitor;
          text = "cmd[update:60000] date '+%A, %d %B'";
          font_size = 20;
          font_family = fontFamily;
          color = "rgba(aab2c5ff)";
          position = "0, 105";
          halign = "center";
          valign = "center";
          zindex = 1;
        }

        {
          monitor = primaryMonitor;
          text = "󰀄  $USER";
          font_size = 18;
          font_family = fontFamily;
          color = "rgba(f5f7ffff)";
          position = "0, -35";
          halign = "center";
          valign = "center";
          zindex = 1;
        }

        {
          monitor = primaryMonitor;
          text = "$FAIL";
          font_size = 14;
          font_family = fontFamily;
          color = "rgba(ff4d78ff)";
          position = "0, -155";
          halign = "center";
          valign = "center";
          zindex = 1;
        }
      ];

      input-field = [
        {
          monitor = primaryMonitor;
          size = "320, 55";
          position = "0, -95";
          halign = "center";
          valign = "center";
          font_family = fontFamily;
          outline_thickness = 1;
          outer_color = "rgba(ffffff24)";
          inner_color = "rgba(151924b8)";
          font_color = "rgba(f5f7ffff)";
          check_color = "rgba(2debffff)";
          fail_color = "rgba(ff4d78ff)";
          capslock_color = "rgba(ffcc33ff)";
          rounding = 5;
          dots_size = 0.2;
          dots_spacing = 0.25;
          dots_center = true;
          fade_on_empty = false;
          placeholder_text = "<span foreground=\"##aab2c5\">Enter password...</span>";
          hide_input = false;
          fail_text = "";
          zindex = 1;
        }
      ];
    };
  };
}
