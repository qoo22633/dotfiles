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
in
{
  # ~/.claude/ はランタイムデータ・認証情報と同居するため、
  # 決してディレクトリ丸ごとは管理せず、必ずファイル単位でリンクする。
  # （pi は個人端末専用のため nix/modules/home/pi.nix → profiles/private.nix で読み込む）
  home.file = lib.mkMerge [
    {
      ".claude/statusline-command.sh".source = self + "/home/.claude/statusline-command.sh";
    }
    (mkMarkdownFiles (self + "/.claude/commands") ".claude/commands")
    (mkMarkdownFiles (self + "/.claude/agents") ".claude/agents")
  ];
}
