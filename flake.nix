{
  description = "Bruno Konrad's personal static website (brunokonrad.com)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        site = pkgs.runCommand "me-myself-and-i" { } ''
          mkdir -p $out
          cp ${./index.html} $out/index.html
          cp ${./styles.css} $out/styles.css
          cp -r ${./assets} $out/assets
          chmod -R u+w $out/assets
          rm -f $out/assets/*.aseprite
        '';
        default = site;
      });

      checks = forAllSystems (pkgs: {
        site-build = pkgs.runCommand "check-me-myself-and-i" { } ''
          test -f ${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/index.html
          test -f ${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/styles.css
          test -f ${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/assets/icon.png
          touch $out
        '';
      });
    };
}
