{
  zshrc.content = ''
    alias ls="lsd --group-directories-first -A"
    alias cat="bat -p"
    alias cd="z"
    alias zed="zeditor"

    REBUILD_SCRIPT="~/nix-config/scripts/rebuild.sh"

    alias nrs="sh $REBUILD_SCRIPT -a switch"
    alias nrt="sh $REBUILD_SCRIPT -a test"
    alias nrbu="sh $REBUILD_SCRIPT -a build"
    alias nrbo="sh $REBUILD_SCRIPT -a boot"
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
        cat ~/.ssh/id_ed25519.pub
      elif command -v pbcopy >/dev/null 2>&1; then
        cat ~/.ssh/id_ed25519.pub | pbcopy
        echo "Public key copied to clipboard."
      else
        cat ~/.ssh/id_ed25519.pub | wl-copy
        echo "Public key copied to clipboard."
      fi
    }

    function reencode() {
      local input="$1"
      local output="''${input:r}.mp4"

      ffmpeg -i "$input" \
        -vf scale=1920:1080 \
        -c:v libsvtav1 -crf 28 -preset 6 \
        -c:a aac -b:a 128k \
        "$output"
    }

    function gifify() {
      local input="$1"
      local output="''${input:r}.gif"

      ffmpeg -i "$input" "$output"
    }
  '';
}
