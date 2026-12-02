# Tool configuration paths exposed for atom-workspace (FY-0044):
# devShells.flakeyard-nix.passthru.flakeyard.toolConfigs lists statix.toml, and
# workspace.forbidToolConfigs passes on a clean project and fails on a project
# with statix.toml.
{
  facts,
  fixture,
  inputs,
  ...
}:
{
  perSystem =
    { pkgs, system, ... }:
    let
      withWorkspace =
        name:
        fixture {
          inherit name;
          module = {
            imports = [ inputs.atom-workspace.flakeModules.default ];
            workspace.forbidToolConfigs = true;
          };
        };
      clean = withWorkspace "good";
      forbidden = withWorkspace "project-config";
      cleanCheck = clean.checks.${system}.workspace-tool-configs;
      failure = pkgs.testers.testBuildFailure forbidden.checks.${system}.workspace-tool-configs;
      assertions = facts pkgs "test-tool-configs-facts" {
        "toolConfigs lists statix.toml" =
          clean.devShells.${system}.flakeyard-nix.passthru.flakeyard.toolConfigs == [ "statix.toml" ];
      };
    in
    {
      checks.test-tool-configs = pkgs.runCommand "test-tool-configs" { } ''
        test -e ${assertions}
        test -e ${cleanCheck}
        log=${failure}/testBuildFailure.log
        cat "$log"
        test "$(grep -cF '  - statix.toml' "$log")" -eq 1
        touch $out
      '';
    };
}
