{
  ls = "eza --icons --git";
  la = "eza -la --icons --git";
  ll = "eza -aahl --icons --git";
  ei = "eza --icons --git";
  ea = "eza -la --icons --git";
  ee = "eza -aahl --icons --git";
  et = ''eza -T -L 3 -a -I "node_modules|.git|.cache" --icons'';
  cat = "bat";
  # origin/HEAD が未設定のリポジトリでは `git remote set-head origin --auto` が必要
  gsp = "git switch $(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's@^origin/@@') && git pull --ff-only";
}
