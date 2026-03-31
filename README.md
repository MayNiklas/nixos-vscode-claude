# nixos-vscode-claude

Fix the [Claude Code](https://docs.anthropic.com/en/docs/claude-code) VS Code extension on NixOS when using VS Code Remote SSH.

## The problem

When using VS Code Remote SSH to connect to a NixOS machine, the Claude Code extension bundles a pre-built `claude` binary at `~/.vscode-server/extensions/anthropic.claude-code-*/resources/native-binary/claude`. This binary doesn't work on NixOS because it references hardcoded library paths that don't exist.

## The solution

This module runs a systemd user service that watches for Claude Code extension installations and replaces the bundled `claude` binary with a symlink to the NixOS `claude-code` package.

Inspired by [nixos-vscode-server](https://github.com/nix-community/nixos-vscode-server), which solves the same problem for VS Code Server's Node.js binary.

## Usage

Add this flake to your inputs:

```nix
{
  inputs = {
    nixos-vscode-claude.url = "github:MayNiklas/nixos-vscode-claude";
  };
}
```

### Home Manager module

```nix
{
  imports = [ nixos-vscode-claude.homeModules.default ];

  services.nixos-vscode-claude.enable = true;
}
```

### Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `services.nixos-vscode-claude.enable` | bool | `false` | Enable the service |
| `services.nixos-vscode-claude.package` | package | `pkgs.claude-code` | The claude-code package to use |
| `services.nixos-vscode-claude.installPaths` | list of str | `["$HOME/.vscode-server/extensions"]` | Paths to watch for extensions |

### Watching additional editors

If you use VS Code Insiders, Cursor, or other forks:

```nix
services.nixos-vscode-claude.installPaths = [
  "$HOME/.vscode-server/extensions"
  "$HOME/.vscode-server-insiders/extensions"
  "$HOME/.cursor-server/extensions"
];
```
