{
  lib,
  stdenvNoCC,
  runCommand,
  yq-go,
  libarchive,

  usingLockfile,
  buildScripts,
  buildPackage,
}:

let
  fetchWorkspaceNodeModules = lib.makeOverridable (
    {
      src,
      pname,
      workspace ? ".",
      lockfilePath ? src + ./pnpm-lock.yaml,
      ...
    }@args:
    let
      lockfile = usingLockfile (
        builtins.fromJSON (
          builtins.readFile (
            runCommand "yaml-to-json" { } "${yq-go}/bin/yq -o json ${../example/pnpm-lock.yaml} > $out"
          )
        )
      );
      resolved = (
        lockfile.resolvePackages src {
          workspaceMember = workspace;
          pname = pname;
          version = ("link:" + workspace);
        }
      );
      args' = removeAttrs args [
        "pname"
        "lockfilePath"
        "workspace"
      ];
    in
    stdenvNoCC.mkDerivation (
      args'
      // {
        pname = "${pname}-node-modules";

        phases = [
          "buildPhase"
          "fixupPhase"
        ];

        nativeBuildInputs = [
          libarchive
        ];

        nodeInputs = map (dep: "${dep.pname}:${buildPackage dep}") (
          builtins.attrValues resolved.dependencies
        );

        buildPhase = ''
          ${buildScripts.linkDeps}
        '';
      }
    )
  );
in
fetchWorkspaceNodeModules
