{
  writeShellApplication,
  inotify-tools,
  coreutils,
  claude-code,
  installPaths ? [ "$HOME/.vscode-server/extensions" ],
}:
let
  claudeBin = "${claude-code}/bin/claude";
  watchDirs = builtins.concatStringsSep " " (map (p: ''"${p}"'') installPaths);
in
writeShellApplication {
  name = "auto-fix-claude-code";
  runtimeInputs = [
    inotify-tools
    coreutils
  ];
  text = ''
    CLAUDE_BIN="${claudeBin}"
    WATCH_DIRS=(${watchDirs})

    fix_claude() {
        local ext_dir="$1"
        local native_bin_dir="$ext_dir/resources/native-binary"
        local marker="$native_bin_dir/.nixos-patched"

        # Skip if already patched with this exact claude binary
        if [[ -f "$marker" ]] && [[ "$(cat "$marker")" == "$CLAUDE_BIN" ]]; then
            return
        fi

        # Wait for the native-binary directory to appear (extension may still be extracting)
        local retries=0
        while [[ ! -d "$native_bin_dir" ]] && [[ $retries -lt 30 ]]; do
            sleep 1
            retries=$((retries + 1))
        done

        if [[ ! -d "$native_bin_dir" ]]; then
            echo "Warning: native-binary directory not found in $ext_dir after 30s"
            return
        fi

        # Replace the claude binary with a symlink to the NixOS package
        rm -f "$native_bin_dir/claude"
        ln -s "$CLAUDE_BIN" "$native_bin_dir/claude"
        echo "$CLAUDE_BIN" > "$marker"
        echo "Patched claude binary in $ext_dir -> $CLAUDE_BIN"
    }

    fix_existing() {
        for watch_dir in "''${WATCH_DIRS[@]}"; do
            if [[ -d "$watch_dir" ]]; then
                for dir in "$watch_dir"/anthropic.claude-code-*/; do
                    if [[ -d "$dir" ]]; then
                        fix_claude "$dir"
                    fi
                done
            fi
        done
    }

    # Fix existing installations on startup
    fix_existing

    # Ensure all watch directories exist
    for watch_dir in "''${WATCH_DIRS[@]}"; do
        mkdir -p "$watch_dir"
    done

    # Watch for new extension installations using monitor mode.
    # inotifywait -m keeps a single persistent inotify watch and streams events
    # to stdout — no respawn gap where events could be missed.
    inotifywait -m -q -e CREATE,MOVED_TO --format '%w%f' "''${WATCH_DIRS[@]}" \
    | while read -r new_path; do
        # Only react to new claude-code extension directories
        if [[ "$(basename "$new_path")" == anthropic.claude-code-* ]]; then
            # Wait for extension extraction to finish
            sleep 2
            fix_claude "$new_path"
        fi
    done
  '';
}
