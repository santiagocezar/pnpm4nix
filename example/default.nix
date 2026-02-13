let
  inherit (import ../. { }) fetchWorkspaceNodeModules;
in

fetchWorkspaceNodeModules {
  pname = "example";
  version = "0.0.0";
  src = ./.;
}
