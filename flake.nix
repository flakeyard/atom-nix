{
  # The upstream inputs (FY-0017): consumers make the atom use their copies
  # with inputs.treefmt-nix.follows = "treefmt-nix"; and
  # inputs.git-hooks.follows = "git-hooks";
  # lib-atom is pinned by the atom in its own flake.lock; consumers neither
  # declare nor follow it (FY-0040).
  inputs = {
    treefmt-nix.url = "git+https://github.com/numtide/treefmt-nix?ref=main&rev=36bb2486e0426bb2b4bee60f62378aa45f8a74e2&shallow=1";
    git-hooks = {
      url = "git+https://github.com/cachix/git-hooks.nix?ref=master&rev=26f3f17f0d64137a569aa30ad953a59ab6662be2&shallow=1";
      # One nixpkgs in the atom's own lock, which action-flake-lock checks
      # (FY-0040). Consumers replace git-hooks with follows, so this does not
      # reach them.
      inputs.nixpkgs.follows = "treefmt-nix/nixpkgs";
    };
    lib-atom.url = "git+https://github.com/flakeyard/lib-atom?ref=v0&rev=f6f32a02f946b71c8ff6ead485957378f76a007f&shallow=1";
  };

  outputs = inputs: { flakeModules.default = import ./nix inputs; };
}
