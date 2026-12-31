{
  pkgs,
  git-hooks,
  system,
}:

git-hooks.lib.${system}.run {
  src = ../.;
  package = pkgs.prek;

  hooks = {
    betterleaks = {
      enable = true;
      package = pkgs.betterleaks;
      entry = "${pkgs.betterleaks}/bin/betterleaks git --pre-commit --redact --staged --verbose";
      pass_filenames = false;
      formatter = false;
    };
    detect-private-keys.enable = true;
    check-added-large-files = {
      enable = true;
      args = [ "--maxkb=500" ];
      stages = [ "pre-commit" ];
    };
    check-merge-conflicts.enable = true;
    nixfmt.enable = true;
    zizmor = {
      enable = true;
      # Match the YAML inputs supported by zizmorcore/zizmor-pre-commit.
      files = ''(^|/)(\.github/(workflows/[^/]+|dependabot)\.ya?ml|action\.ya?ml|\.pre-commit-(config|hooks)\.ya?ml)$'';
      require_serial = true;
      args = [ "--no-progress" ];
    };
  };
}
