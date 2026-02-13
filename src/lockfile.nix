{
  fetchurl,
  lib,
  utils,
}:

let
  inherit (utils) removePeers;
  usingLockfile = lockfile: rec {
    fetchPackage =
      {
        pname,
        version,
        ...
      }:
      let
        bareName = lib.last (lib.splitString "/" pname); # remove the scope
        normalizedVersion = removePeers version;
      in
      if (lib.hasPrefix "link:" version) then
        null
      else
        fetchurl {
          url = "https://registry.npmjs.org/${pname}/-/${bareName}-${normalizedVersion}.tgz";
          hash = lockfile.packages.${"${pname}@${normalizedVersion}"}.resolution.integrity;
        };

    resolvePackages =
      srcRoot:
      {
        workspaceMember ? null,
        pname,
        version,
      }:
      if (lib.hasPrefix "link:" version) then
        let
          pathJoin = lib.removePrefix "/" (
            builtins.toString /${workspaceMember}/${(lib.removePrefix "link:" version)}
          );
          resolved = if pathJoin == "" then "." else pathJoin;
        in
        {
          src = srcRoot + "/${resolved}";
          inherit pname version;
          dependencies = builtins.mapAttrs (
            pname: info:
            resolvePackages srcRoot {
              workspaceMember = resolved;
              inherit pname;
              inherit (info) version;
            }
          ) lockfile.importers.${resolved}.dependencies;
        }
      else
        {
          src = fetchPackage {
            inherit pname version;
          };
          inherit pname version;
          dependencies =
            builtins.mapAttrs
              (
                pname: version:
                resolvePackages srcRoot {
                  inherit pname version;
                }
              )
              (
                lockfile.snapshots.${"${pname}@${version}"}.dependencies or { }
                // lockfile.snapshots.${"${pname}@${version}"}.optionalDependencies or { }
              );
        };

    getDependencies =
      {
        workspaceMember ? null,
        pname,
        version,
      }:
      if (lib.hasPrefix "link:" version) then
        let
          pathJoin = lib.removePrefix "/" (
            builtins.toString /${workspaceMember}/${(lib.removePrefix "link:" version)}
          );
          resolved = if pathJoin == "" then "." else pathJoin;
        in
        builtins.mapAttrs (pname: info: {
          workspaceMember = resolved;
          inherit pname;
          inherit (info) version;
        }) lockfile.importers.${resolved}.dependencies
      else
        builtins.mapAttrs (pname: version: {
          inherit pname version;
        }) (lockfile.snapshots.${"${pname}@${version}"}.dependencies or { });
  };
in
usingLockfile
