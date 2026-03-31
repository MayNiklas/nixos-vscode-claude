{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.nixos-vscode-claude;

  auto-fix-claude-code = pkgs.callPackage ../pkgs/auto-fix-claude-code.nix {
    claude-code = cfg.package;
    installPaths = cfg.installPaths;
  };
in
{
  options.services.nixos-vscode-claude = {
    enable = lib.mkEnableOption "auto-fix Claude Code binary in VS Code Remote Server for NixOS";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.claude-code;
      defaultText = lib.literalExpression "pkgs.claude-code";
      description = "The claude-code package to symlink into the VS Code extension directory.";
    };

    installPaths = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "$HOME/.vscode-server/extensions" ];
      description = ''
        Paths to watch for Claude Code VS Code extension installations.
        Add additional paths for VS Code Insiders, Cursor, etc.
      '';
      example = [
        "$HOME/.vscode-server/extensions"
        "$HOME/.vscode-server-insiders/extensions"
        "$HOME/.cursor-server/extensions"
      ];
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.services.auto-fix-claude-code = {
      Unit = {
        Description = "Auto-fix Claude Code binary in VS Code Remote Server for NixOS";
      };
      Service = {
        Type = "simple";
        ExecStart = "${auto-fix-claude-code}/bin/auto-fix-claude-code";
        Restart = "always";
        RestartSec = 5;
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
