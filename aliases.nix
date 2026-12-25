{ lib, pkgs, ... }:
{
  zshrc.content = ''
    alias ls="lsd --group-directories-first -A"
    alias cat="bat -p"
    alias cd="z"
    alias zed="zeditor"

    REBUILD_SCRIPT="$HOME/nix-config/scripts/rebuild.sh"

    alias nrs="bash \"$REBUILD_SCRIPT\" -a switch"
    alias nrbu="bash \"$REBUILD_SCRIPT\" -a build"
    ${lib.optionalString (!pkgs.stdenv.hostPlatform.isDarwin) ''
      alias nrt="bash \"$REBUILD_SCRIPT\" -a test"
      alias nrbo="bash \"$REBUILD_SCRIPT\" -a boot"
    ''}
    alias ncg="nh clean all -q"

    i () {
      if [[ $# -eq 0 ]]; then
        nix-shell
      else
        nix-shell -p "$@"
      fi
    }

    function sshkey() {
      if [[ -n $SSH_CONNECTION ]]; then
        echo "Not running copy command over SSH."
        command cat ~/.ssh/id_ed25519.pub
      elif command -v pbcopy >/dev/null 2>&1; then
        command cat ~/.ssh/id_ed25519.pub | pbcopy
        echo "Public key copied to clipboard."
      elif command -v wl-copy >/dev/null 2>&1; then
        command cat ~/.ssh/id_ed25519.pub | wl-copy
        echo "Public key copied to clipboard."
      else
        command cat ~/.ssh/id_ed25519.pub
      fi
    }

    function reencode() {
      if [[ $# -lt 1 ]]; then
        echo "Usage: reencode <input-file>" >&2
        return 2
      fi
      local input="$1"
      local output="''${input:r}.mp4"
      if [[ "$output" == "$input" ]]; then
        output="''${input:r}.reencoded.mp4"
      fi

      ffmpeg -i "$input" \
        -vf scale=1920:1080 \
        -c:v libsvtav1 -crf 28 -preset 6 \
        -c:a aac -b:a 128k \
        "$output"
    }

    function gifify() {
      if [[ $# -lt 1 ]]; then
        echo "Usage: gifify <input-file>" >&2
        return 2
      fi
      local input="$1"
      local output="''${input:r}.gif"
      if [[ "$output" == "$input" ]]; then
        output="''${input:r}.converted.gif"
      fi

      ffmpeg -i "$input" "$output"
    }
  '';
}
