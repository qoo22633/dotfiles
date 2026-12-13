{
  self,
  inputs,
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

  sharedSkillsDirs = [
    (self + "/home/.agents/skills")
    (inputs.yomiyasu + "/skills")
    (inputs.cursor-plugins + "/pstack/skills")
  ];
  mkSkillFiles =
    srcDir: dstPrefix:
    let
      entries = builtins.readDir srcDir;
      skillNames = builtins.filter (
        name: entries.${name} == "directory" && builtins.pathExists (srcDir + "/${name}/SKILL.md")
      ) (builtins.attrNames entries);
    in
    lib.genAttrs' skillNames (name: {
      name = "${dstPrefix}/${name}";
      value.source = srcDir + "/${name}";
    });
in
{
  # 認証情報や手動インストールしたスキルを残すため、設定は項目単位でリンクする。
  # （pi は個人端末専用のため nix/modules/home/pi.nix → profiles/private.nix で読み込む）
  home.file = lib.mkMerge (
    [
      {
        ".claude/statusline-command.sh".source = self + "/home/.claude/statusline-command.sh";
      }
      (mkMarkdownFiles (self + "/.claude/commands") ".claude/commands")
      (mkMarkdownFiles (self + "/.claude/agents") ".claude/agents")
    ]
    ++ lib.concatMap (srcDir: [
      (mkSkillFiles srcDir ".agents/skills")
      (mkSkillFiles srcDir ".claude/skills")
    ]) sharedSkillsDirs
  );
}
