{
  description = "Nextcloud preview provider for FreeCAD (.FCStd) files";

  inputs = {
    nixpkgs.url = "tarball+https://git.tatikoma.dev/corpix/nixpkgs/archive/corpix.tar.gz";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
    in
    {
      devShells = forAllSystems (pkgs:
        let
          php = pkgs.php.withExtensions ({ enabled, all }:
            enabled ++ [ all.zip all.gd ]);
        in
        {
          default = pkgs.mkShell {
            packages = [
              php
              php.packages.composer
            ];
          };
        });
    };
}
