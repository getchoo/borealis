{
  config,
  lib,
  inputs,
  ...
}:

# Only apply when this has been called from a NixOS module where the user is enabled or HM directly
lib.mkIf (config.borealis.users.seth.enable or config.seth.standalone.enable) {
  nixpkgs.overlays = [
    inputs.getchvim.overlays.default
  ];
}
