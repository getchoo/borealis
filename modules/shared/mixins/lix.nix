{ lib, ... }:

{
  # Keep this opt-in
  lix.enableOverlay = lib.mkDefault false;
}
