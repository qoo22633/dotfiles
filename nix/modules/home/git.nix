{ local, ... }:
{
  programs.git = {
    enable = true;

    # ~/.config/git/ignore に出力される（旧 .config/git/ignore から移行）
    ignores = [
      "**/.claude/settings.local.json"
    ];

    settings = {
      user = {
        name = local.gitName;
        email = local.gitEmail;
      };

      merge = {
        conflictStyle = "zdiff3";
      };

      ghq = {
        root = "~/ghq";
      };
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      side-by-side = true;
      line-numbers = true;
      navigate = true; # use n and N to move between diff sections
      dark = true;
    };
  };
}
