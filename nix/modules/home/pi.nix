{
  self,
  lib,
  ...
}:
let
  # pi extensions: 直下のファイル（*.ts）と共通部品ディレクトリ（lib/）を項目単位でリンク
  piExtDir = self + "/home/.pi/agent/extensions";
  piExtEntries = builtins.readDir piExtDir;
  piExtFiles = builtins.listToAttrs (
    map (name: {
      name = ".pi/agent/extensions/${name}";
      value = {
        source = piExtDir + "/${name}";
      };
    }) (builtins.attrNames piExtEntries)
  );

  # pi skills: SKILL.md を持つ自作 skill だけをスキル単位でリンク（他パッケージの skill と共存）
  piSkillsDir = self + "/home/.pi/agent/skills";
  piSkillsEntries = builtins.readDir piSkillsDir;
  piSkillNames = builtins.filter (
    name:
    piSkillsEntries.${name} == "directory"
    && builtins.pathExists (piSkillsDir + "/${name}/SKILL.md")
  ) (builtins.attrNames piSkillsEntries);
  piSkillFiles = builtins.listToAttrs (
    map (name: {
      name = ".pi/agent/skills/${name}";
      value = {
        source = piSkillsDir + "/${name}";
      };
    }) piSkillNames
  );
in
{
  # 個人端末専用の pi 設定（profiles/private.nix から import）。
  # ~/.pi/agent/ は認証情報（auth.json）やセッションと同居するため項目単位でリンクする。
  home.file = lib.mkMerge [
    {
      # model-fallback/state.json は実行時に書き換わるため config.json のみ管理
      ".pi/agent/AGENTS.md".source = self + "/home/.pi/agent/AGENTS.md";
      ".pi/agent/model-fallback/config.json".source =
        self + "/home/.pi/agent/model-fallback/config.json";
    }
    piExtFiles
    piSkillFiles
  ];
}
