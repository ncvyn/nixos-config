# This uses the official Zed nightly flake cache and then applies a FHS wrapper. This is to avoid rebuilding Zed in case the Hydra build is broken.

{ inputs, ... }:
let
  substituters = [
    "https://zed.cachix.org"
    "https://zed-industries.cachix.org"
  ];
  trustedPublicKeys = [
    "zed.cachix.org-1:/pHQ6dpMsAZk2DiP4WCL0p9YDNKWj2Q5FL20bNmw1cU="
    "zed-industries.cachix.org-1:fgVpvtdF+ssrgP1lB6EusuR3uM6bNcncWduKxri3u6Y="
  ];

  zedFhs =
    pkgs:
    let
      zed = inputs.zed.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    pkgs.buildFHSEnv {
      name = "zeditor";

      targetPkgs =
        p: with p; [
          glibc
          openssl
          libcap
          zlib
        ];

      extraBwrapArgs = [
        "--bind-try /etc/nixos/ /etc/nixos/"
        "--ro-bind-try /etc/xdg/ /etc/xdg/"
      ];

      extraInstallCommands = ''
        ln -s "${zed}/share" "$out/"
        ln -s "$out/bin/zeditor" "$out/bin/zed"
      '';

      runScript = "${zed}/bin/zed";
    };
in
{
  flake-file = {
    inputs.zed.url = "github:zed-industries/zed/nightly";
    nixConfig = {
      extra-substituters = substituters;
      extra-trusted-public-keys = trustedPublicKeys;
    };
  };

  den.aspects.coding.editors = {
    nixos =
      { pkgs, ... }:
      {
        nix.settings = {
          extra-substituters = substituters;
          extra-trusted-public-keys = trustedPublicKeys;
        };

        environment.systemPackages = [
          (zedFhs pkgs)
          pkgs.bubblewrap
        ];
      };

    hjem = {
      xdg.config.files = {
        "zed/settings.json" = {
          type = "copy";
          source = ./editors-zed-settings.json;
          permissions = "664";
        };
        "zed/keymap.json" = {
          type = "copy";
          source = ./editors-zed-keymap.json;
          permissions = "664";
        };
      };
    };
  };
}
