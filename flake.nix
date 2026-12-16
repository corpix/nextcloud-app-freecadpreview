{
  description = "Nextcloud preview provider for FreeCAD (.FCStd) files";

  inputs = {
    omnixiah.url = "tarball+https://git.tatikoma.dev/omnixiah/omnixiah/archive/master.tar.gz";
  };

  outputs = { self, omnixiah }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f:
        omnixiah.lib.genAttrs systems (system: f omnixiah.pkgs.${system});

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
