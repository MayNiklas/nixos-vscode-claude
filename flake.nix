{
  description = "Fix Claude Code extension on NixOS when using VS Code Remote SSH";

  outputs =
    { self }:
    {
      homeModules.default = import ./modules/home.nix;
      homeModules.claude-code = import ./modules/home.nix;
    };
}
