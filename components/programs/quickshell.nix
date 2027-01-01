{
  inputs,
  settings,
  ...
}: {
  imports = [inputs.quickshell-config.homeManagerModules.default];

  my.quickshell.mode =
    if settings.name == "laptop"
    then "pinned"
    else "local";
}
