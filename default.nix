{
  pkgs ? import <nixpkgs> { },
}:

let
  selfPkgs = {
    utils = callPackage ./src/utils.nix { };
    usingLockfile = callPackage ./src/lockfile.nix { };
    buildScripts = callPackage ./src/build-scripts { };
    fetchWorkspaceNodeModules = callPackage ./src/fetch-workspace-node-modules.nix { };
    buildPackage = callPackage ./src/build-package.nix { };
  };

  callPackage = pkgs.lib.callPackageWith (pkgs // selfPkgs);
in

selfPkgs
