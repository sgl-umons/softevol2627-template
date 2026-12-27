# The reproducible environment of the project: `nix develop` starts a shell with exactly these programs and packages,
# in the versions fixed by flake.lock. Add what you need to the two lists below; search for names on
# https://search.nixos.org/packages.
{
  description = "Tic Tac Toe: development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }:
    let
      forAllSystems = f: nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [
            # Python with its packages
            (pkgs.python3.withPackages (python: [
              python.sismic
            ]))
            # other programs
          ];
          # Python finds the code of the project from its main folder: `import src.core...`
          shellHook = ''
            export PYTHONPATH="$PWD"
          '';
        };
      });
    };
}
