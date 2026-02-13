{
  lib,
}:

{
  removePeers = version: lib.head (builtins.split "\\(" version);
  # uh, that's all for now?
}
