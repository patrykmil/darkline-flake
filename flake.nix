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

      version = "0.0.0-dev-288";
      release = {
        x86_64-linux = {
          url = "https://anoma.ly/release/darkline/files/46e2f37d852fbed21ed47d5fbf5a1e720daab856f298b3b7a0ea9acd26578ab4/darkline-${version}-linux-x64.deb";
          hash = "sha256-RuLzfYUvvtIe1H1fv1oecg2quFbymLO3oOqazSZXirQ=";
        };
        aarch64-linux = {
          url = "https://anoma.ly/release/darkline/files/328d53df4fc68ecf78dd329f1c42892ed478245fd10c55bf0b2607fdd44cdefc/darkline-${version}-linux-arm64.deb";
          hash = "sha256-Mo1T30/Gjs943TKfHEKJLtR4JF/RDFW/CyYH/dRM3vw=";
        };
      };

      mkDarkline =
        pkgs:
        pkgs.stdenv.mkDerivation {
          pname = "darkline";
          inherit version;
          src = pkgs.fetchurl release.${pkgs.stdenv.hostPlatform.system};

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
