{
  description = "Nextcloud preview provider for FreeCAD (.FCStd) files";

  inputs = {
    nixpkgs.url = "tarball+https://git.tatikoma.dev/omnixiah/nixpkgs/archive/omnixiah.tar.gz";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));

      mkApp = pkgs: pkgs.stdenvNoCC.mkDerivation {
        pname = "nextcloud-app-freecadpreview";
        version = "0.1.0";
        src = self;
        dontBuild = true;
        installPhase = ''
          runHook preInstall
          mkdir -p $out
          cp -r appinfo lib readme.md $out/
          runHook postInstall
        '';
        meta = {
          description = "Nextcloud preview provider for FreeCAD (.FCStd) files";
          homepage = "https://github.com/corpix/nextcloud-app-freecadpreview";
          license = pkgs.lib.licenses.agpl3Only;
          platforms = pkgs.lib.platforms.all;
        };
      };
    in
    {
      overlays.default = final: prev: {
        nextcloud-app-freecadpreview = mkApp final;
      };

      packages = forAllSystems (pkgs: {
        default = mkApp pkgs;
        nextcloud-app-freecadpreview = mkApp pkgs;
      });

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
