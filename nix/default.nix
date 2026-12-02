# The root module of atom-nix (FY-0017). It fails when the consumer locks
# treefmt-nix or git-hooks.nix a second time, imports the modules of both and
# the atom's modules. The atom's inputs and the root of the repository reach
# the other files only as function arguments (FY-0039).
atomInputs:
{ inputs, ... }:
let
  root = ./..;
  # The functions that atoms share, of the revision the atom pins (FY-0040).
  shared = atomInputs.lib-atom.lib;
  upstream = shared.upstream {
    atom = "atom-nix";
    own = atomInputs;
    consumer = inputs;
  };
  # The warning of the next major version, with lib of the consumer's nixpkgs.
  warning =
    lib:
    shared.warning {
      inherit lib;
      atom = "atom-nix";
      inherit root;
    };
  # The configuration file of statix (FY-0037) and its path (FY-0044), shared
  # by the hook and the shell.
  statixConfig =
    { lib, self }:
    shared.config
      {
        inherit lib;
        atom = "atom-nix";
        project = self.outPath;
      }
      {
        tool = "statix";
        default = root + "/config/statix.toml";
        names = [ "statix.toml" ];
      };
in
{
  key = toString ./default.nix;
  _file = ./default.nix;
  imports = [
    (upstream "treefmt-nix" atomInputs.treefmt-nix.flakeModule)
    (upstream "git-hooks" atomInputs.git-hooks.flakeModule)
    ./treefmt.nix
    (import ./hooks.nix { inherit root statixConfig; })
    (import ./checks.nix {
      inherit (atomInputs) git-hooks;
      inherit (shared) domain;
      inherit warning;
    })
    (import ./shell.nix { inherit statixConfig warning; })
  ];
}
