{
  name = "desktop";
  usr = {
    username = "aidant";
    kb = {
      layout = "us";
      keymap = "us";
    };
    display = let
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
      wm = "hyprland";
      pointerSensitivity = -0.8;
      monitors = [main portrait];
      hyprlandExtraConfig = ''
        hl.env("LIBVA_DRIVER_NAME", "nvidia")
        hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
        hl.config({ opengl = { nvidia_anti_flicker = true } })

        hl.monitor({ output = "${main.name}", mode = "${main.mode}", position = "0x0", scale = 1 })
        hl.monitor({ output = "${portrait.name}", mode = "${portrait.mode}", position = "2560x-820", scale = 1, transform = 3 })
        for id = 1, 10 do
            hl.workspace_rule({ workspace = tostring(id), monitor = "${main.name}" })
        end
        hl.workspace_rule({ workspace = "11", monitor = "${portrait.name}", persistent = true, default = true })
        hl.workspace_rule({ workspace = "r[11-11] w[tv1]", gaps_out = { top = 640, right = 10, bottom = 640, left = 10 } })
        hl.window_rule({ match = { class = "discord" }, monitor = "${portrait.name}" })
      '';
      statusbar = "eww";
      backend = "wayland";
    };
    terminal = "ghostty";
  };
  sys = {
    hostname = "nixos";
  };
  importFiles = [
    # Programs
    ../../components/programs/git.nix
    ../../components/programs/bash.nix
    ../../components/programs/codex.nix

    # Services
    ../../components/services/caffeine.nix
  ];
}
