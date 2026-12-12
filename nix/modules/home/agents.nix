{
  self,
  lib,
  ...
}:
let
  # 指定ディレクトリ直下の *.md をファイル単位で home.file エントリに変換する
  mkMarkdownFiles =
    srcDir: dstPrefix:
    let
      entries = builtins.readDir srcDir;
      mdNames = builtins.filter (
        name: entries.${name} == "regular" && lib.hasSuffix ".md" name
      ) (builtins.attrNames entries);
    in
    builtins.listToAttrs (
      map (name: {
        name = "${dstPrefix}/${name}";
        value = {
          source = srcDir + "/${name}";
        };
      }) mdNames
    );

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
  # ~/.claude/ や ~/.pi/agent/ はランタイムデータ・認証情報（auth.json 等）と同居するため、
  # 決してディレクトリ丸ごとは管理せず、必ずファイル／項目単位でリンクする。
  home.file = lib.mkMerge [
    {
      # Claude Code
      ".claude/statusline-command.sh".source = self + "/home/.claude/statusline-command.sh";

      # pi（model-fallback/state.json は実行時に書き換わるため config.json のみ管理）
      ".pi/agent/AGENTS.md".source = self + "/home/.pi/agent/AGENTS.md";
      ".pi/agent/model-fallback/config.json".source =
        self + "/home/.pi/agent/model-fallback/config.json";
    }
    (mkMarkdownFiles (self + "/.claude/commands") ".claude/commands")
    (mkMarkdownFiles (self + "/.claude/agents") ".claude/agents")
    piExtFiles
    piSkillFiles
  ];
}
