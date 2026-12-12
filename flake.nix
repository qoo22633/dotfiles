{
  description = "Personal macOS dotfiles managed with nix-darwin (and mise)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 端末固有・非公開の設定（ユーザー名、社用 email、追加モジュール等）。
    # この public リポジトリにはダミー（./nix/local-example）だけを持ち、
    # 実適用時は scripts/nix-switch.sh が ~/.config/dotfiles-local を --override-input で注入する。
    local.url = "path:./nix/local-example";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      local,
      ...
    }:
    let
      mkDarwinHost =
        {
          hostname,
          profile,
          formFactor,
          system ? "aarch64-darwin",
        }:
        nix-darwin.lib.darwinSystem {
          inherit system;
          specialArgs = {
            inherit
              self
              inputs
              local
              hostname
              profile
              formFactor
              ;
          };
          modules = [
            ./nix/modules/darwin/base.nix
            ./nix/modules/darwin/defaults.nix
            ./nix/modules/darwin/homebrew.nix
            ./nix/modules/darwin/${formFactor}.nix
            ./nix/hosts/${hostname}
            local.darwinModule
          ];
        };
    in
    {
      darwinConfigurations = {
        private-macbook = mkDarwinHost {
          hostname = "private-macbook";
          profile = "private";
          formFactor = "laptop";
        };

        work-macbook = mkDarwinHost {
          hostname = "work-macbook";
          profile = "work";
          formFactor = "laptop";
        };

        private-macmini = mkDarwinHost {
          hostname = "private-macmini";
          profile = "private";
          formFactor = "desktop";
        };
      };
    };
}
