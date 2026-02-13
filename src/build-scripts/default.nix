{ writers }:

let
  nuScript = name: writers.writeNu name (builtins.readFile ./${name});
in
{
  unpackSelf = nuScript "unpack-self.nu";
  linkDeps = nuScript "link-deps.nu";
}
