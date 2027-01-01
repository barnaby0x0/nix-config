{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.programs.skills;

  libreofficeSkills = builtins.fetchGit {
    url = "https://github.com/dfk1352/libreoffice-skills";
    rev = "39ea28a197188f220dc504ff1c1d3f8ea1543f91";
  };

    pmSkills = builtins.fetchGit {
    url = "https://github.com/mohitagw15856/pm-claude-skills";
    rev = "f04474c1aa9ebe44f89c9963c008e5b28683d3b1";
  };

  skills = {
    libreoffice-calc = "${libreofficeSkills}/skills/libreoffice-calc";
    currency-rates = "${pmSkills}/skills/currency-rates";
  };

  zipSkill =
    name: src:
    pkgs.runCommand "${name}.zip" { nativeBuildInputs = [ pkgs.zip ]; } ''
      cd ${src}
      zip -qr $out .
    '';

  # Python capable d'importer "uno"
  lo = pkgs.libreoffice;
  loPython = pkgs.writeShellScriptBin "lo-python" ''
    export PYTHONPATH="${lo.unwrapped}/lib/libreoffice/program''${PYTHONPATH:+:$PYTHONPATH}"
    exec ${lo.unwrapped.python}/bin/python3 "$@"
  '';
in
{
  options.my.programs.skills.enable = lib.mkEnableOption "Skills pour agents";

  config = lib.mkIf cfg.enable {
    home.packages = [
      lo
      loPython
    ];

    xdg.configFile = lib.mapAttrs' (
      name: src: lib.nameValuePair "opencode/skills/${name}" { source = src; }
    ) skills;

    xdg.dataFile = lib.mapAttrs' (
      name: src: lib.nameValuePair "openwebui-skills/${name}.zip" { source = zipSkill name src; }
    ) skills;
  };
}
