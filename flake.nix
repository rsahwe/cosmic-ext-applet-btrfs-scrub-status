{
  description = "Flake for the btrfs scrub status COSMIC applet";

  inputs = {
    nixpkgs.url = "github:NixOs/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } rec {
      systems = [ "x86_64-linux" ];
      perSystem =
        { self', pkgs, lib, ... }:
        {
          packages.cosmic-ext-applet-btrfs-scrub-status =
            let
              manifest = fromTOML (builtins.readFile ./Cargo.toml);
            in
            pkgs.rustPlatform.buildRustPackage {
              pname = manifest.package.name;
              version = manifest.package.version;
              src = ./.;
              nativeBuildInputs = [ pkgs.libcosmicAppHook ];

              cargoHash = "sha256-PJnimg9aPAr0ewliJNdeB1ZLwSipJc3NuW9aQZ3QNQ0=";

              meta = {
                description = manifest.package.description;
                homepage = manifest.package.repository;
                license = lib.licenses.mit;
                mainProgram = manifest.package.name;
                platforms = systems;
              };

              postInstall = 
                ''
                  install -Dm0644 resources/app.desktop $out/share/applications/com.github.rsahwe.cosmic-ext-applet-btrfs-scrub-status.desktop
                '';
            };

          packages.default = self'.packages.cosmic-ext-applet-btrfs-scrub-status;
        };
    };
}
