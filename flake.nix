{
  description = "Pending updates, last upgrade and Arch news for your shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenv.mkDerivation {
          pname = "canaryfetch";
          version = "0.1.0";
          src = ./.;

          nativeBuildInputs = [ pkgs.nim ];

          buildPhase = ''
            runHook preBuild
            nim c -d:release --hints:off --nimcache:$TMPDIR/nimcache canaryfetch.nim
            runHook postBuild
          '';

          doCheck = true;
          checkPhase = ''
            runHook preCheck
            nim r --hints:off --nimcache:$TMPDIR/testcache tests/tests.nim
            runHook postCheck
          '';

          # checkupdates and curl come from the host; a PATH wrapper would slow startup
          installPhase = ''
            runHook preInstall
            install -Dm755 canaryfetch $out/bin/canaryfetch
            install -Dm644 config.example.ini $out/share/doc/canaryfetch/config.example.ini
            runHook postInstall
          '';

          meta = {
            description = "Pending updates, last upgrade and Arch news for your shell";
            homepage = "https://github.com/axshx/canaryfetch";
            license = pkgs.lib.licenses.gpl3Only;
            platforms = pkgs.lib.platforms.linux;
            mainProgram = "canaryfetch";
          };
        };
      });
    };
}
