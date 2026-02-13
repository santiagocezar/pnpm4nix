{
  lib,
  stdenvNoCC,
  libarchive,

  utils,
  buildScripts,
}:

let
  buildPackage = lib.makeOverridable (
    {
      pname,
      version,
      dependencies,
      ...
    }@args:
    let
      args' = removeAttrs args [
        "pname"
        "version"
        "dependencies"
      ];
    in
    stdenvNoCC.mkDerivation (
      args'
      // {
        pname = "${pname}";
        version = utils.removePeers version;

        phases = [
          "unpackPhase"
          "buildPhase"
          "fixupPhase"
        ];

        nativeBuildInputs = [
          libarchive
        ];

        nodeInputs = map (dep: "${dep.pname}:${buildPackage dep}") (builtins.attrValues dependencies);

        unpackPhase = ''
          ${buildScripts.unpackSelf}
        '';

        buildPhase = ''
          ${buildScripts.linkDeps}
        '';
      }
    )
  );
in
buildPackage
