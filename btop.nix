{ config, ... }:
let
  topConfig = config;

  defaultPalettes = {
    blue = {
      c1 = "#4EA1FF";
      c2 = "#6C8AFF";
      c3 = "#B4D7FF";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#E06C75";
    };
    green = {
      c1 = "#4CAF50";
      c2 = "#81C784";
      c3 = "#A5D6A7";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#E53935";
    };
    purple = {
      c1 = "#B76CFF";
      c2 = "#8A6CFF";
      c3 = "#CDB4FF";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#E06C75";
    };
    yellow = {
      c1 = "#FFEA00";
      c2 = "#FFD54F";
      c3 = "#FFF59D";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#E06C75";
    };
    red = {
      c1 = "#FF4D4D";
      c2 = "#D13F3F";
      c3 = "#FF8A8A";
      selectedFg = "#111827";
      warn = "#FFB000";
      err = "#CC0000";
    };
    jellyfin = {
      c1 = "#AA5CC3";
      c2 = "#7274CB";
      c3 = "#3A8CD4";
      selectedFg = "#FFFFFF";
      warn = "#C48DD5";
      err = "#E06C75";
    };
    nix = {
      c1 = "#77b6e1";
      c2 = "#4d6fb7";
      c3 = "#B4D7FF";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#E06C75";
    };
  };

  mkTheme = name: p: ''
    # Shell-matched btop theme: ${name}
    theme[main_bg]=""
    theme[main_fg]="#E6EDF7"
    theme[title]="${p.c1}"
    theme[hi_fg]="${p.c3}"
    theme[selected_bg]="${p.c1}"
    theme[selected_fg]="${p.selectedFg}"
    theme[inactive_fg]="#5C6370"
    theme[graph_text]="#E6EDF7"
    theme[meter_bg]="#2B3042"
    theme[proc_misc]="${p.c3}"

    theme[cpu_box]="${p.c1}"
    theme[mem_box]="${p.c2}"
    theme[net_box]="${p.c3}"
    theme[proc_box]="${p.c2}"
    theme[div_line]="#3B4258"

    theme[temp_start]="${p.c3}"
    theme[temp_mid]="${p.warn}"
    theme[temp_end]="${p.err}"

    theme[cpu_start]="${p.c2}"
    theme[cpu_mid]="${p.c1}"
    theme[cpu_end]="${p.c3}"

    theme[free_start]="${p.c3}"
    theme[free_mid]="${p.c1}"
    theme[free_end]="${p.c2}"

    theme[cached_start]="${p.c2}"
    theme[cached_mid]="${p.c1}"
    theme[cached_end]="${p.c3}"

    theme[available_start]="${p.c1}"
    theme[available_mid]="${p.c3}"
    theme[available_end]="${p.c2}"

    theme[used_start]="${p.c1}"
    theme[used_mid]="${p.warn}"
    theme[used_end]="${p.err}"

    theme[download_start]="${p.c2}"
    theme[download_mid]="${p.c1}"
    theme[download_end]="${p.c3}"

    theme[upload_start]="${p.c3}"
    theme[upload_mid]="${p.c2}"
    theme[upload_end]="${p.c1}"

    theme[process_start]="${p.c3}"
    theme[process_mid]="${p.c1}"
    theme[process_end]="${p.warn}"
  '';
in
{
  perSystem =
    { pkgs, ... }:
    let
      wrap = extra: topConfig.flake.wrappers.btop.wrap ({ inherit pkgs; } // extra);
      colorNames = builtins.attrNames defaultPalettes;
    in
    {
      packages = builtins.listToAttrs (
        map (name: {
          name = "btop-${name}";
          value = wrap { theme = name; };
        }) colorNames
      );
    };

  flake.wrappers.btop =
    {
      config,
      lib,
      pkgs,
      wlib,
      ...
    }:
    let
      toBtopConf = lib.generators.toKeyValue {
        mkKeyValue = lib.generators.mkKeyValueDefault {
          mkValueString =
            v:
            if builtins.isBool v then
              (if v then "True" else "False")
            else if builtins.isString v then
              ''"${v}"''
            else
              toString v;
        } " = ";
      };

      themesDir = "${placeholder config.outputName}/share/btop/themes";
      configsDir = "${placeholder config.outputName}/share/btop/configs";
    in
    {
      imports = [ wlib.modules.default ];

      options = {
        defaultTheme = lib.mkOption {
          type = lib.types.str;
          default = "blue";
          description = "Fallback btop palette name when OMP_THEME is unset or unknown.";
        };

        theme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Fixed btop palette name. When null, inherits dynamically from IN_NIX_SHELL, PATH, and OMP_THEME.";
        };

        settings = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.oneOf [
              lib.types.bool
              lib.types.float
              lib.types.int
              lib.types.str
            ]
          );
          default = { };
          description = "Additional btop.conf settings merged with the active shell theme.";
        };

        palettes = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                c1 = lib.mkOption {
                  type = lib.types.str;
                  description = "Primary hex color.";
                };
                c2 = lib.mkOption {
                  type = lib.types.str;
                  description = "Secondary hex color.";
                };
                c3 = lib.mkOption {
                  type = lib.types.str;
                  description = "Tertiary hex color.";
                };
                selectedFg = lib.mkOption {
                  type = lib.types.str;
                  default = "#111827";
                  description = "Foreground hex color for selected rows.";
                };
                warn = lib.mkOption {
                  type = lib.types.str;
                  default = "#FFB86B";
                  description = "Warning/mid-gradient hex color.";
                };
                err = lib.mkOption {
                  type = lib.types.str;
                  default = "#E06C75";
                  description = "Critical/end-gradient hex color.";
                };
              };
            }
          );
          default = defaultPalettes;
          description = "btop theme palettes mirroring Oh My Posh palettes.";
        };
      };

      config = {
        package = lib.mkDefault pkgs.btop;

        settings = {
          theme_background = lib.mkDefault false;
          truecolor = lib.mkDefault true;
          rounded_corners = lib.mkDefault true;
        };

        constructFiles =
          lib.mapAttrs' (
            name: p:
            lib.nameValuePair "theme-${name}" {
              relPath = "share/btop/themes/${name}.theme";
              content = mkTheme name p;
            }
          ) config.palettes
          // lib.mapAttrs' (
            name: _:
            lib.nameValuePair "config-${name}" {
              relPath = "share/btop/configs/${name}.conf";
              content = toBtopConf (
                config.settings
                // {
                  color_theme = "${name}.theme";
                }
              );
            }
          ) config.palettes;

        runShell = [
          {
            name = "BTOP_SELECT_THEME";
            before = [
              "NIX_PATH_ADDITIONS"
              "NIX_PATH_PREFIXES"
            ];
            data = ''
              _btop_has_cfg=0
              _btop_has_themes_dir=0
              _btop_skip=0
              for _btop_arg in "$@"; do
                case "$_btop_arg" in
                  --)
                    break
                    ;;
                  -h|--help|-V|--version|--default-config)
                    _btop_skip=1
                    ;;
                  -c|--config|--config=*)
                    _btop_has_cfg=1
                    ;;
                  --themes-dir|--themes-dir=*)
                    _btop_has_themes_dir=1
                    ;;
                esac
              done

              if [ "$_btop_skip" -eq 0 ]; then
                if [ "$_btop_has_themes_dir" -eq 0 ]; then
                  set -- --themes-dir "${themesDir}" "$@"
                fi

                if [ "$_btop_has_cfg" -eq 0 ]; then
                  ${
                    if config.theme != null then
                      ''
                        _btop_theme=${lib.escapeShellArg config.theme}
                      ''
                    else
                      ''
                        case "''${PATH:-}" in
                          /nix/store/*) _btop_in_nix=1 ;;
                          *) _btop_in_nix=0 ;;
                        esac

                        if [ -n "''${IN_NIX_SHELL:-}" ] || [ "$_btop_in_nix" -eq 1 ]; then
                          _btop_theme="nix"
                        else
                          _btop_theme="''${OMP_THEME:-${config.defaultTheme}}"
                        fi
                      ''
                  }

                  _btop_cfg="${configsDir}/$_btop_theme.conf"
                  [ -f "$_btop_cfg" ] || _btop_cfg="${configsDir}/${config.defaultTheme}.conf"

                  set -- --config "$_btop_cfg" "$@"
                fi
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
      defaultBtop = topConfig.flake.wrappers.btop.wrap {
        inherit pkgs;
        defaultTheme = config.ompTheme;
      };
      btopWrapper = config.btopPackage;
    in
    {
      options.btopPackage = lib.mkOption {
        type = lib.types.package;
        default = defaultBtop;
        description = "Wrapped btop package added to zsh runtimePkgs.";
      };

      config = {
        runtimePkgs = [
          btopWrapper
        ];
      };
    };

  flake.modules.generic.btop = {
    imports = [
      topConfig.flake.wrappers.btop.install
    ];

    wrappers.btop.enable = true;
  };

  flake.modules.generic.zsh =
    { config, lib, ... }:
    {
      imports = [
        topConfig.flake.modules.generic.btop
      ];

      wrappers.btop.defaultTheme = lib.mkDefault config.wrappers.zsh.ompTheme;
      wrappers.zsh.btopPackage = lib.mkDefault config.wrappers.btop.wrapper;
    };
}
