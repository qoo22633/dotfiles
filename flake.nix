{
  description = "Personal macOS dotfiles managed with nix-darwin, home-manager, and mise";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Rex 拡張（Pure Lua モジュールを flake.lock でバージョン固定して home-manager で配置）
    rex-extensions = {
      url = "github:luongnv89/rex-extensions";
      flake = false;
    };
    rex-worktrunk = {
      url = "github:haxybaxy/rex-worktrunk";
      flake = false;
    };
    # leaf（ターミナル PDF/Markdown リーダー）の Rex プラグイン（lua/leaf のみ配置）
    leaf = {
      url = "github:DeepanshuMishraa/leaf";
      flake = false;
    };

    yomiyasu = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };
    cursor-plugins = {
      url = "github:cursor/plugins";
      flake = false;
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
      home-manager,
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

            home-manager.darwinModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "before-home-manager";
              home-manager.extraSpecialArgs = {
                inherit
                  self
                  inputs
                  local
                  hostname
                  profile
                  formFactor
                  ;
              };
              home-manager.users.${local.username} = {
                imports = [
                  ./nix/modules/home/base.nix
                  ./nix/modules/home/profiles/${profile}.nix
                  local.homeModule
                ];
              };
            }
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
