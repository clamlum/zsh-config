{
  zshrc.content = ''
    f () {
      local -a env_prefix=()
      local -a nix_flags=()
      local -a args=()
      local impure=0

      for arg in "$@"; do
        if [[ "$arg" == "-i" ]]; then
          impure=1
        else
          args+=("$arg")
        fi
      done

      if (( impure )); then
        env_prefix=(env NIXPKGS_ALLOW_UNFREE=1)
        nix_flags=(--impure)
      fi

      if [[ ''${#args[@]} -eq 0 ]]; then
        if [[ -f flake.nix ]]; then
          "''${env_prefix[@]}" nix develop "''${nix_flags[@]}"
        else
          "''${env_prefix[@]}" nix-shell
        fi
      else
        "''${env_prefix[@]}" nix shell "''${nix_flags[@]}" "''${args[@]/#/nixpkgs#}"
      fi
    }
  '';
}
