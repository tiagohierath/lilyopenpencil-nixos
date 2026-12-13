{
  description = "Declarative Nix package for the OpenPencil desktop app";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forEachSystem = nixpkgs.lib.genAttrs systems;
    in {
      packages = forEachSystem (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in {
          openpencil = pkgs.callPackage ./package.nix { };
          default = self.packages.${system}.openpencil;
        });

      apps = forEachSystem (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/openpencil";
        };
      });

      nixosModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.programs.lilyopenpencil;
        in {
          options.programs.lilyopenpencil = {
            enable = lib.mkEnableOption "LilyOpenPencil";
            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.system}.default;
              description = "OpenPencil package to install.";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];

            # Make the declarative defaults effective even when the host does
            # not enable XDG integration elsewhere in its configuration.
            xdg.mime.enable = true;

            # Keep file and URI opens on the wrapped launcher. This also
            # repairs installations where an older AppImage handler was
            # registered directly against the extracted binary.
            xdg.mime.defaultApplications = {
              "x-scheme-handler/openpencil" = "openpencil.desktop";
              "application/x-pencil-pen" = "openpencil.desktop";
              "application/x-sketch" = "openpencil.desktop";
              "application/x-figma" = "openpencil.desktop";
              "application/x-figjam" = "openpencil.desktop";
              "application/x-figma-slides" = "openpencil.desktop";
              "application/vnd.jgraph.mxfile" = "openpencil.desktop";
              "text/vnd.mermaid" = "openpencil.desktop";
            };
          };
        };
    };
}
