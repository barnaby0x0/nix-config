{ ... }:

{
  nixpkgs.overlays = [
    (final: prev:
      let
        stripDoc = p:
          if p.version == "3.14.11" then
            p // { doc = final.runCommand "python-${p.version}-doc-empty" { } "mkdir -p $out"; }
          else p;
      in
      {
        python3 = stripDoc prev.python3;
        python314 = stripDoc prev.python314;
      })
  ];
}