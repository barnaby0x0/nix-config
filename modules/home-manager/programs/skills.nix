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

  currencyConverter = builtins.fetchGit {
    url = "https://github.com/dkyazzentwatwa/chatgpt-skills";
    rev = "103b4308f65df393e76765cb1ce12395d9cf5106";
  };

  skills = {
    libreoffice-calc = "${libreofficeSkills}/skills/libreoffice-calc";
    currency-converter = "${currencyConverter}/skills/currency-converter";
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
