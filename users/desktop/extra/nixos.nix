{config, pkgs, ...}: {
  networking.nat = {
    enable = true;
    internalInterfaces = ["ens3"];
    externalInterface = "wg0";
    forwardPorts = [
      {
        sourcePort = 3000;
        proto = "tcp";
        destination = "192.168.0.6:3000";
      }
    ];
  };
  services.resolved.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  services.xserver.videoDrivers = ["nvidia"];

  services.pipewire = {
    # NoiseTorch's GUI extracts its LADSPA plugin to /tmp, which PipeWire
    # 1.6 no longer permits PulseAudio clients to load.  Load the packaged
    # plugin directly in PipeWire instead and expose a filtered microphone.
    extraLadspaPackages = [pkgs.rnnoise-plugin.ladspa];
    extraConfig.pipewire."99-input-denoising" = {
      "context.modules" = [
        {
          name = "libpipewire-module-filter-chain";
          args = {
            "node.description" = "NoiseTorch Microphone for HyperX QuadCast S Source";
            "media.name" = "NoiseTorch Microphone for HyperX QuadCast S Source";
            "filter.graph" = {
              nodes = [
                {
                  type = "ladspa";
                  name = "rnnoise";
                  plugin = "librnnoise_ladspa";
                  label = "noise_suppressor_stereo";
                  control = {
                    "VAD Threshold (%)" = 50.0;
                  };
                }
              ];
            };
            "audio.position" = ["FL" "FR"];
            "capture.props" = {
              "node.name" = "capture.rnnoise_source";
              "node.passive" = true;
            };
            "playback.props" = {
              "node.name" = "input.rnnoise_source";
              "media.class" = "Audio/Source";
            };
          };
        }
      ];
    };
  };
  programs.noisetorch.enable = false;
  services.ratbagd.enable = true;
  services.udev.packages = [pkgs.bazecor];

  virtualisation.docker.daemon.settings.insecure-registries = ["192.168.1.101:5000"];
}
