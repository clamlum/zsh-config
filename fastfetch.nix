{ config, ... }:
let
  topConfig = config;

  defaultPalettes = {
    blue = {
      c1 = "38;2;78;161;255"; # #4EA1FF
      c2 = "38;2;108;138;255"; # #6C8AFF
      c3 = "38;2;180;215;255"; # #B4D7FF
    };
    green = {
      c1 = "38;2;76;175;80"; # #4CAF50
      c2 = "38;2;129;199;132"; # #81C784
      c3 = "38;2;165;214;167"; # #A5D6A7
    };
    purple = {
      c1 = "38;2;183;108;255"; # #B76CFF
      c2 = "38;2;138;108;255"; # #8A6CFF
      c3 = "38;2;205;180;255"; # #CDB4FF
    };
    yellow = {
      c1 = "38;2;255;234;0"; # #FFEA00
      c2 = "38;2;255;213;79"; # #FFD54F
      c3 = "38;2;255;245;157"; # #FFF59D
    };
    red = {
      c1 = "38;2;255;77;77"; # #FF4D4D
      c2 = "38;2;209;63;63"; # #D13F3F
      c3 = "38;2;204;0;0"; # #CC0000
    };
    jellyfin = {
      c1 = "38;2;170;92;195"; # #AA5CC3
      c2 = "38;2;114;116;203"; # #7274CB
      c3 = "38;2;58;140;212"; # #3A8CD4
    };
    nix = {
      c1 = "38;2;119;182;225"; # #77b6e1
      c2 = "38;2;77;111;183"; # #4d6fb7
      c3 = "38;2;119;182;225"; # #77b6e1
    };
  };

  nixosMiniLogo = builtins.concatStringsSep "\n" [
    "$1⠀⠀⠀⠀⠀⠀⠀⣼⣿⣦⠀⠀⠀⠀$2⢿⣿⣷⡄⠀⢀⣴⣿⣦⠀⠀⠀⠀⠀⠀⠀"
    "$1⠀⠀⠀⠀⠀⠀⠀⠙⣿⣿⣷⡀⠀⠀$2⠈⢻⣿⣿⣆⣾⣿⣿⠃⠀⠀⠀⠀⠀⠀⠀"
    "$1⠀⠀⠀⠀⢠⣤⣤⣤⣼⣿⣿⣷⣤⣤⣤⣤$2⢻⣿⣿⣿⡿⠁⠀⠀⠀$1⡀⠀⠀⠀⠀"
    "$1⠀⠀⠀⠠⠿⠿⠿⠿⠿⠿⠿⠿⠿⠿⠿⠿⠷$2⠹⣿⣿⣧⠀⠀$1⢀⣼⣷⡄⠀⠀⠀"
    "$2⠀⠀⠀⠀⠀⠀⠀⢀⣾⣿⣿⠃⠀⠀⠀⠀⠀⠀⠹⣿⣿⣧$1⢀⣾⣿⣿⠃⠀⠀⠀"
    "$2⠀⣀⣀⣀⣀⣀⣠⣾⣿⡿⠃⠀⠀⠀⠀⠀⠀⠀⠀⠘⣿⠏$1⣿⣿⣿⣁⣀⣀⣀⠀"
    "$2⠰⣿⣿⣿⣿⣿⣿⣿⡿$1⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⣿⣿⣿⣿⣿⣿⣿⣿⠂"
    "$2⠀⠈⠉⠉⣹⣿⣿⡟$1⣼⣿⣄⠀⠀⠀⠀⠀⠀⠀⠀⣰⣿⣿⡟⠁⠀⠀⠀⠀⠀⠀"
    "$2⠀⠀⠀⣰⣿⣿⡟⠀$1⢻⣿⣿⣆⠀⠀⠀⠀⠀⠀⠴⠿⠿⠟⠀⠀⠀⠀⠀⠀⠀⠀"
    "$2⠀⠀⠀⠈⢿⠏⠀⠀⠀$1⢻⣿⣿⣧$2⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠁⠀⠀⠀"
    "$1⠀⠀⠀⠀⠀⠀⠀⠀⣰⣿⣿⣿⣿⣧$2⠉⠉⠉⠉⢿⣿⣿⣏⠉⠉⠉⠀⠀⠀⠀⠀"
    "$1⠀⠀⠀⠀⠀⠀⠀⣰⣿⣿⡟⠙⣿⣿⣷⡀⠀⠀⠀$2⢻⣿⣿⣆⠀⠀⠀⠀⠀⠀⠀"
    "$1⠀⠀⠀⠀⠀⠀⠀⠹⠿⠏⠀⠀⠘⠿⠿⠷⠀⠀⠀⠀$2⠻⠿⠏⠀⠀⠀⠀⠀⠀⠀"
  ];
in
{
  perSystem =
    { pkgs, ... }:
    let
      wrap = extra: topConfig.flake.wrappers.fastfetch.wrap ({ inherit pkgs; } // extra);
      colorNames = builtins.attrNames defaultPalettes;
    in
    {
      packages =
        {
          fastfetch-mini = wrap { mini = true; };
        }
        // builtins.listToAttrs (
          builtins.concatMap (name: [
            {
              name = "fastfetch-${name}";
              value = wrap { theme = name; };
            }
            {
              name = "fastfetch-${name}-mini";
              value = wrap {
                theme = name;
                mini = true;
              };
            }
          ]) colorNames
        );
    };

  flake.wrappers.fastfetch =
    {
      config,
      lib,
      pkgs,
      wlib,
      ...
    }:
    let
      mkConfig = name: p: {
        logo =
          if name == "jellyfin" then
            {
              type = "file";
              source = config.constructFiles.logo-jellyfin-full.path;
              padding = {
                top = 1;
                left = 1;
                right = 3;
              };
            }
          else
            {
              type = "file";
              source = config.constructFiles.logo-nixos-full.path;
              color = {
                "1" = p.c1;
                "2" = p.c2;
              };
              padding = {
                top = 1;
                left = 1;
                right = 3;
              };
            };

        display = {
          separator = "  ";
        };

        modules = [
          {
            type = "title";
            color = {
              user = p.c1;
              at = "dim_white";
              host = p.c2;
            };
          }
          {
            type = "custom";
            format = "╭─ System ───────────────────────────";
            outputColor = p.c1;
          }
          {
            type = "os";
            key = "│  OS      ";
            keyColor = p.c1;
          }
          {
            type = "kernel";
            key = "│  Kernel  ";
            keyColor = p.c1;
          }
          {
            type = "command";
            key = "│  Gen     ";
            keyColor = p.c1;
            text = ''set -- /nix/var/nix/profiles/system-*-link; gen=$(readlink /nix/var/nix/profiles/system | cut -d- -f2); echo "#$gen ($# total)"'';
          }
          {
            type = "packages";
            key = "│  Packages";
            keyColor = p.c1;
            disabled = [ "brew" ];
          }
          {
            type = "uptime";
            key = "│  Uptime  ";
            keyColor = p.c1;
          }

          {
            type = "custom";
            format = "├─ Session ──────────────────────────";
            outputColor = p.c2;
          }
          {
            type = "wm";
            key = "│  WM      ";
            keyColor = p.c2;
          }
          {
            type = "shell";
            key = "│  Shell   ";
            keyColor = p.c2;
          }
        ]
        ++ lib.optional (name == "nix") {
          type = "command";
          key = "│  NixShell";
          keyColor = p.c2;
          text = ''[ -n "$IN_NIX_SHELL" ] && echo "active ($IN_NIX_SHELL)" || echo "active (nix store)"'';
        }
        ++ [
          {
            type = "terminal";
            key = "│  Terminal";
            keyColor = p.c2;
          }
          {
            type = "display";
            key = "│  Display ";
            keyColor = p.c2;
            compactType = "original-with-refresh-rate";
          }

          {
            type = "custom";
            format = "├─ Hardware ─────────────────────────";
            outputColor = p.c3;
          }
          {
            type = "cpu";
            key = "│  CPU     ";
            keyColor = p.c3;
            temp = !pkgs.stdenv.hostPlatform.isDarwin;
            format = "{name~0,26} ({cores-online}){?temperature} - {temperature}{?}";
          }
          {
            type = "gpu";
            key = "│  GPU     ";
            keyColor = p.c3;
            temp = !pkgs.stdenv.hostPlatform.isDarwin;
          }
          {
            type = "memory";
            key = "│  Memory  ";
            keyColor = p.c3;
          }
          {
            type = "disk";
            key = "│  Disk    ";
            keyColor = p.c3;
            folders = "/";
            format = "{size-used} / {size-total} ({size-percentage}) - {filesystem}";
          }
          {
            type = "battery";
            key = "│  Battery ";
            keyColor = p.c3;
          }

          {
            type = "custom";
            format = "╰────────────────────────────────────";
            outputColor = p.c3;
          }
          {
            type = "colors";
            paddingLeft = 2;
            symbol = "circle";
          }
        ];
      };

      mkMiniConfig = name: p: {
        logo =
          if name == "jellyfin" then
            {
              type = "file";
              source = config.constructFiles.logo-jellyfin-mini.path;
              padding = {
                top = 0;
                left = 2;
                right = 3;
              };
            }
          else
            {
              type = "file";
              source = config.constructFiles.logo-nixos-mini.path;
              color = {
                "1" = p.c1;
                "2" = p.c2;
              };
              padding = {
                top = 0;
                left = 1;
                right = 3;
              };
            };

        display = {
          separator = "  ";
        };

        modules = [
          {
            type = "title";
            color = {
              user = p.c1;
              at = "dim_white";
              host = p.c2;
            };
          }
          {
            type = "custom";
            format = "╭─ System ───────────────────────────";
            outputColor = p.c1;
          }
          {
            type = "os";
            key = "│  OS      ";
            keyColor = p.c1;
          }
          {
            type = "kernel";
            key = "│  Kernel  ";
            keyColor = p.c1;
          }
          {
            type = "custom";
            key = "│  Packages";
            keyColor = p.c1;
            format = "{$FASTFETCH_PACKAGES}";
          }
          {
            type = "uptime";
            key = "│  Uptime  ";
            keyColor = p.c1;
          }

          {
            type = "custom";
            format = "├─ Hardware ─────────────────────────";
            outputColor = p.c2;
          }
          {
            type = "cpu";
            key = "│  CPU     ";
            keyColor = p.c2;
            temp = !pkgs.stdenv.hostPlatform.isDarwin;
            format = "{name~0,26} ({cores-online}){?temperature} - {temperature}{?}";
          }
          (
            if pkgs.stdenv.hostPlatform.isDarwin then
              {
                type = "custom";
                key = "│  GPU     ";
                keyColor = p.c2;
                format = "{$FASTFETCH_GPU}";
              }
            else
              {
                type = "gpu";
                key = "│  GPU     ";
                keyColor = p.c2;
                temp = true;
              }
          )
          {
            type = "memory";
            key = "│  Memory  ";
            keyColor = p.c2;
          }
          {
            type = "disk";
            key = "│  Disk    ";
            keyColor = p.c2;
            folders = "/";
            format = "{size-used} / {size-total} ({size-percentage}) - {filesystem}";
          }

          {
            type = "custom";
            format = "╰────────────────────────────────────";
            outputColor = p.c2;
          }
          {
            type = "colors";
            paddingLeft = 2;
            symbol = "circle";
          }
        ];
      };

      themesDir = "${placeholder config.outputName}/share/fastfetch/themes";
    in
    {
      imports = [ wlib.modules.default ];

      options = {
        defaultTheme = lib.mkOption {
          type = lib.types.str;
          default = "blue";
          description = "Fallback Fastfetch palette name when OMP_THEME is unset or unknown.";
        };

        theme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Fixed Fastfetch palette name. When null, inherits dynamically from IN_NIX_SHELL, PATH, and OMP_THEME.";
        };

        mini = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Use the compact mini layout by default.";
        };

        palettes = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                c1 = lib.mkOption {
                  type = lib.types.str;
                  description = "Primary ANSI SGR color sequence.";
                };
                c2 = lib.mkOption {
                  type = lib.types.str;
                  description = "Secondary ANSI SGR color sequence.";
                };
                c3 = lib.mkOption {
                  type = lib.types.str;
                  description = "Tertiary ANSI SGR color sequence.";
                };
              };
            }
          );
          default = defaultPalettes;
          description = "Fastfetch theme palettes mirroring Oh My Posh palettes.";
        };
      };

      config = {
        package = lib.mkDefault pkgs.fastfetch;

        runtimePkgs = [ pkgs.coreutils ];

        constructFiles =
          {
            logo-nixos-mini = {
              relPath = "share/fastfetch/logos/nixos-mini.txt";
              content = nixosMiniLogo;
            };
            logo-nixos-full = {
              relPath = "share/fastfetch/logos/nixos-full.txt";
              content = builtins.readFile ./logos/nixos-full.txt;
            };
            logo-jellyfin-mini = {
              relPath = "share/fastfetch/logos/jellyfin-mini.txt";
              content = builtins.readFile ./logos/jellyfin-mini.txt;
            };
            logo-jellyfin-full = {
              relPath = "share/fastfetch/logos/jellyfin-full.txt";
              content = builtins.readFile ./logos/jellyfin-full.txt;
            };
            packages-only = {
              relPath = "share/fastfetch/packages-only.json";
              content = builtins.toJSON {
                logo.type = "none";
                modules = [
                  {
                    type = "packages";
                    disabled = [ "brew" ];
                  }
                ]
                ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin {
                  type = "gpu";
                };
              };
            };
          }
          // lib.mapAttrs' (
            name: p:
            lib.nameValuePair "theme-${name}" {
              relPath = "share/fastfetch/themes/${name}.json";
              content = builtins.toJSON (mkConfig name p);
            }
          ) config.palettes
          // lib.mapAttrs' (
            name: p:
            lib.nameValuePair "theme-mini-${name}" {
              relPath = "share/fastfetch/themes/mini/${name}.json";
              content = builtins.toJSON (mkMiniConfig name p);
            }
          ) config.palettes;

        runShell = [
          {
            name = "FASTFETCH_SELECT_THEME";
            before = [
              "NIX_PATH_ADDITIONS"
              "NIX_PATH_PREFIXES"
            ];
            data = ''
              _ff_has_cfg=0
              _ff_mini=${if config.mini then "1" else "0"}
              _ff_args=()
              for _ff_arg in "$@"; do
                case "$_ff_arg" in
                  -c|--config|--config=*)
                    _ff_has_cfg=1
                    _ff_args+=("$_ff_arg")
                    ;;
                  -m|--mini)
                    _ff_mini=1
                    ;;
                  *)
                    _ff_args+=("$_ff_arg")
                    ;;
                esac
              done

              if [ "$_ff_has_cfg" -eq 0 ]; then
                ${
                  if config.theme != null then
                    ''
                      _ff_theme=${lib.escapeShellArg config.theme}
                    ''
                  else
                    ''
                      case "''${PATH:-}" in
                        /nix/store/*) _ff_in_nix=1 ;;
                        *) _ff_in_nix=0 ;;
                      esac

                      if [ -n "''${IN_NIX_SHELL:-}" ] || [ "$_ff_in_nix" -eq 1 ]; then
                        _ff_theme="nix"
                      else
                        _ff_theme="''${OMP_THEME:-${config.defaultTheme}}"
                      fi
                    ''
                }

                if [ "$_ff_mini" -eq 1 ]; then
                  _ff_dir="${themesDir}/mini"
                else
                  _ff_dir="${themesDir}"
                fi

                _ff_cfg="$_ff_dir/$_ff_theme.json"
                [ -f "$_ff_cfg" ] || _ff_cfg="$_ff_dir/${config.defaultTheme}.json"

                set -- -c "$_ff_cfg" "''${_ff_args[@]}"
              fi

              if [ "$_ff_mini" -eq 1 ] && [ -z "''${FASTFETCH_PACKAGES:-}"${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin '' -o -z "''${FASTFETCH_GPU:-}"''} ]; then
                _ff_cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
                _ff_cache="$_ff_cache_dir/fastfetch-packages"
                _ff_key="$(${pkgs.coreutils}/bin/readlink -f /run/current-system 2>/dev/null || true):$(${pkgs.coreutils}/bin/readlink -f "/etc/profiles/per-user/''${USER:-}" 2>/dev/null || true):$(${pkgs.coreutils}/bin/readlink -f "$HOME/.nix-profile" 2>/dev/null || true)"
                _ff_cached_key=""
                _ff_pkgs=""
                ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''_ff_gpu=""''}
                if [ -r "$_ff_cache" ]; then
                  {
                    IFS= read -r _ff_cached_key || true
                    IFS= read -r _ff_pkgs || true
                    ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''IFS= read -r _ff_gpu || true''}
                  } < "$_ff_cache"
                fi
                if [ "$_ff_cached_key" != "$_ff_key" ] || [ -z "$_ff_pkgs" ]${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin '' || [ -z "$_ff_gpu" ]''}; then
                  _ff_out="$(${lib.getExe config.package} -c ${lib.escapeShellArg config.constructFiles.packages-only.path} --pipe --key-type none 2>/dev/null || true)"
                  {
                    IFS= read -r _ff_pkgs || true
                    ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''IFS= read -r _ff_gpu || true''}
                  } <<< "$_ff_out"
                  if [ -n "$_ff_pkgs" ] && ${pkgs.coreutils}/bin/mkdir -p "$_ff_cache_dir" 2>/dev/null; then
                    _ff_tmp="$_ff_cache.tmp.$$"
                    ${
                      if pkgs.stdenv.hostPlatform.isDarwin then
                        ''printf '%s\n%s\n%s\n' "$_ff_key" "$_ff_pkgs" "$_ff_gpu" > "$_ff_tmp" 2>/dev/null && ${pkgs.coreutils}/bin/mv -f "$_ff_tmp" "$_ff_cache" 2>/dev/null || ${pkgs.coreutils}/bin/rm -f "$_ff_tmp"''
                      else
                        ''printf '%s\n%s\n' "$_ff_key" "$_ff_pkgs" > "$_ff_tmp" 2>/dev/null && ${pkgs.coreutils}/bin/mv -f "$_ff_tmp" "$_ff_cache" 2>/dev/null || ${pkgs.coreutils}/bin/rm -f "$_ff_tmp"''
                    }
                  fi
                fi
                export FASTFETCH_PACKAGES="''${_ff_pkgs:-unknown}"
                ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''export FASTFETCH_GPU="''${_ff_gpu:-unknown}"''}
              fi
            '';
          }
        ];
      };
    };

  flake.wrappers.zsh =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      defaultFastfetch = topConfig.flake.wrappers.fastfetch.wrap {
        inherit pkgs;
        defaultTheme = config.ompTheme;
      };
      fastfetchWrapper = config.fastfetchPackage;
    in
    {
      options.fastfetchPackage = lib.mkOption {
        type = lib.types.package;
        default = defaultFastfetch;
        description = "Wrapped fastfetch package used by zsh startup and runtimePkgs.";
      };

      config = {
        runtimePkgs = [
          fastfetchWrapper
        ];

        zshrc.content = lib.mkOrder 1200 ''
          if [[ -t 1 && "''${NO_FASTFETCH:-0}" != "1" && "''${SHLVL:-1}" -le 1 && "''${TERM_PROGRAM:-}" != "vscode" && "''${ZED_TERM:-}" != "true" && "''${TERMINAL_EMULATOR:-}" != "JetBrains-JediTerm" ]]; then
            () {
              local _ff_theme _ff_cfg _ff_key _ff_cache _ff_tmp _ff_cached_key="" _ff_pkgs=""${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin '' _ff_gpu="" _ff_out=""''}
              if [[ -n "''${IN_NIX_SHELL:-}" || "$PATH" == /nix/store/* ]]; then
                _ff_theme="nix"
              else
                _ff_theme="''${OMP_THEME:-${config.ompTheme}}"
              fi
              _ff_key="''${''${:-/run/current-system}:A}:''${''${:-/etc/profiles/per-user/$USER}:A}:''${''${:-$HOME/.nix-profile}:A}"
              _ff_cache="$ZSH_CACHE_DIR/fastfetch-packages"
              if [[ -r "$_ff_cache" ]]; then
                {
                  IFS= read -r _ff_cached_key
                  IFS= read -r _ff_pkgs
                  ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''IFS= read -r _ff_gpu''}
                } < "$_ff_cache"
              fi
              if [[ "$_ff_cached_key" != "$_ff_key" || -z "$_ff_pkgs" ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''|| -z "$_ff_gpu" ''} ]]; then
                _ff_tmp="$_ff_cache.tmp.$$"
                ${
                  if pkgs.stdenv.hostPlatform.isDarwin then
                    ''
                      _ff_out="$(${pkgs.fastfetch}/bin/fastfetch -c "${fastfetchWrapper}/share/fastfetch/packages-only.json" --pipe --key-type none 2>/dev/null)"
                      {
                        IFS= read -r _ff_pkgs
                        IFS= read -r _ff_gpu
                      } <<< "$_ff_out"
                      if [[ -n "$_ff_pkgs" ]]; then
                        printf '%s\n%s\n%s\n' "$_ff_key" "$_ff_pkgs" "$_ff_gpu" >| "$_ff_tmp" && mv -f "$_ff_tmp" "$_ff_cache" || rm -f "$_ff_tmp"
                      fi
                    ''
                  else
                    ''
                      _ff_pkgs="$(${pkgs.fastfetch}/bin/fastfetch -c "${fastfetchWrapper}/share/fastfetch/packages-only.json" --pipe --key-type none 2>/dev/null)"
                      if [[ -n "$_ff_pkgs" ]]; then
                        printf '%s\n%s\n' "$_ff_key" "$_ff_pkgs" >| "$_ff_tmp" && mv -f "$_ff_tmp" "$_ff_cache" || rm -f "$_ff_tmp"
                      fi
                    ''
                }
              fi
              _ff_cfg="${fastfetchWrapper}/share/fastfetch/themes/mini/''${_ff_theme}.json"
              [[ -f "$_ff_cfg" ]] || _ff_cfg="${fastfetchWrapper}/share/fastfetch/themes/mini/${config.ompTheme}.json"
              FASTFETCH_PACKAGES="''${_ff_pkgs:-unknown}" ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''FASTFETCH_GPU="''${_ff_gpu:-unknown}" ''}${pkgs.fastfetch}/bin/fastfetch -c "$_ff_cfg"
            }
          fi
        '';
      };
    };

  flake.modules.generic.fastfetch = {
    imports = [
      topConfig.flake.wrappers.fastfetch.install
    ];

    wrappers.fastfetch.enable = true;
  };

  flake.modules.generic.zsh =
    { config, lib, ... }:
    {
      imports = [
        topConfig.flake.modules.generic.fastfetch
      ];

      wrappers.fastfetch.defaultTheme = lib.mkDefault config.wrappers.zsh.ompTheme;
      wrappers.zsh.fastfetchPackage = lib.mkDefault config.wrappers.fastfetch.wrapper;
    };
}
