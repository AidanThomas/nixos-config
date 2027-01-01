{...}: {
  services.upower.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  virtualisation.docker.daemon.settings.insecure-registries = ["192.168.1.111:5000"];
}
