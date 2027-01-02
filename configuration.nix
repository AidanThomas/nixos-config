{
  lib,
  pkgs,
  settings,
  ...
}: {
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    useOSProber = true;
    efiSupport = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages;
  boot.loader.timeout = -1;

  networking.hostName = settings.sys.hostname;
  networking.hosts = {
  };
  networking.firewall.allowedTCPPorts = settings.sys.allowedTCPPorts;
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/London";

  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  hardware.graphics.enable = true;

  services.xserver = {
    enable = true;

    windowManager.bspwm.enable =
      if settings.usr.display.wm == "bspwm"
      then true
      else false;

    xkb = {
      layout = settings.usr.kb.layout;
      variant = "";
    };
  };

  programs.hyprland =
    if settings.usr.display.wm == "hyprland"
    then {
      enable = true;
      xwayland.enable = true;
    }
    else {};

  # Wayland stuff for running Hyprland
  environment.sessionVariables =
    if settings.usr.display.wm == "hyprland"
    then {
      WLR_NO_HARDWARE_CURSORS = "1";
      NIXOS_OZONE_WL = "1";
    }
    else {};

  services.displayManager = {
    sddm.enable = true;
    defaultSession = settings.usr.display.defaultSession;
    autoLogin = lib.mkIf settings.sys.autoLogin {
      enable = true;
      user = settings.usr.username;
    };
  };

  services.pulseaudio.enable = false;
  security.pam.services.hyprlock = {};
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    audio.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };

  services.mozillavpn.enable = true;

  environment.shells = with pkgs; [bash zsh];
  users.defaultUserShell = pkgs.bash;

  console.keyMap = settings.usr.kb.keymap;

  users.users.${settings.usr.username} = {
    isNormalUser = true;
    description = settings.usr.description;
    extraGroups = ["networkmanager" "wheel" "docker"];
    packages = [];
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.allowUnfreePredicate = _: true;

  environment.systemPackages = [
    pkgs.${settings.sys.editor}
    pkgs.wget
    pkgs.git
    pkgs.firefox
    pkgs.libnotify
  ];

  programs.dconf.enable = true;
  programs.steam.enable = true;
  programs.steam.extraCompatPackages = [pkgs.proton-ge-bin];

  virtualisation.docker = {
    enable = true;
  };

  system.stateVersion = settings.sys.stateVersion;
  nix.settings.experimental-features = ["nix-command" "flakes"];
}
