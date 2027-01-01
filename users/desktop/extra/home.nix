{pkgs, ...}: {
  home.packages = with pkgs; [
    moq
    prismlauncher
    waywall
    ninjabrain-bot
    piper
    bazecor
  ];
}
