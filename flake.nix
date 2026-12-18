{
  description = "Darkline - fast native PDF reader and CLI (prebuilt release)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      release = import ./sources.nix;

      mkDarkline =
        pkgs:
        pkgs.stdenv.mkDerivation {
          pname = "darkline";
          version = release.version;
          src = pkgs.fetchurl release.sources.${pkgs.stdenv.hostPlatform.system};

          nativeBuildInputs = [ pkgs.autoPatchelfHook ];

          # DT_NEEDED of the two binaries.
          buildInputs = [ pkgs.stdenv.cc.cc.lib ];

          # The GUI binary dlopens these; the CLI dlopens fontconfig and SANE.
          runtimeDependencies = with pkgs; [
            fontconfig
            libX11
            libXcursor
            libglvnd
            libxcb
            libxkbcommon
            sane-backends
            vulkan-loader
            wayland
          ];

          unpackPhase = ''
            runHook preUnpack
            ar x $src
            tar xf data.tar.*
            runHook postUnpack
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p $out
            cp -r usr/* $out/
            runHook postInstall
          '';

          meta = {
            description = "Fast native PDF reader with the darkline CLI";
            homepage = "https://github.com/anomalyco/darkline";
            license = pkgs.lib.licenses.mit;
            mainProgram = "darkline";
            platforms = systems;
          };
        };
    in
    {
      packages = forAllSystems (pkgs: {
        default = mkDarkline pkgs;
        darkline = mkDarkline pkgs;
      });

      overlays.default = final: prev: {
        darkline = self.packages.${final.system}.default;
      };
    };
}
