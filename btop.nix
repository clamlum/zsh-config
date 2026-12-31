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
      err = "#F43F5E";
      cpuStart = "#38BDF8";
      cpuMid = "#FACC15";
      cpuEnd = "#F43F5E";
    };
    green = {
      c1 = "#4CAF50";
      c2 = "#81C784";
      c3 = "#A5D6A7";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#EF4444";
      cpuStart = "#34D399";
      cpuMid = "#FACC15";
      cpuEnd = "#F43F5E";
    };
    purple = {
      c1 = "#B76CFF";
      c2 = "#8A6CFF";
      c3 = "#CDB4FF";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#F43F5E";
      cpuStart = "#A855F7";
      cpuMid = "#FACC15";
      cpuEnd = "#F43F5E";
    };
    yellow = {
      c1 = "#FFEA00";
      c2 = "#FFD54F";
      c3 = "#FFF59D";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#EF4444";
      cpuStart = "#38BDF8";
      cpuMid = "#FFEA00";
      cpuEnd = "#EF4444";
    };
    red = {
      c1 = "#FF4D4D";
      c2 = "#D13F3F";
      c3 = "#FF8A8A";
      selectedFg = "#111827";
      warn = "#FFB000";
      err = "#FF2E4C";
      cpuStart = "#38BDF8";
      cpuMid = "#FB923C";
      cpuEnd = "#FF2E4C";
    };
    jellyfin = {
      c1 = "#AA5CC3";
      c2 = "#7274CB";
      c3 = "#3A8CD4";
      selectedFg = "#FFFFFF";
      warn = "#FFB86B";
      err = "#F43F5E";
      cpuStart = "#3A8CD4";
      cpuMid = "#E879F9";
      cpuEnd = "#FB923C";
    };
    nix = {
      c1 = "#77b6e1";
      c2 = "#4d6fb7";
      c3 = "#B4D7FF";
      selectedFg = "#111827";
      warn = "#FFB86B";
      err = "#F43F5E";
      cpuStart = "#77B6E1";
      cpuMid = "#FBBF24";
      cpuEnd = "#F43F5E";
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

    theme[temp_start]="${p.tempStart}"
    theme[temp_mid]="${p.tempMid}"
    theme[temp_end]="${p.tempEnd}"

    theme[cpu_start]="${p.cpuStart}"
    theme[cpu_mid]="${p.cpuMid}"
    theme[cpu_end]="${p.cpuEnd}"

    theme[free_start]="${p.freeStart}"
    theme[free_mid]="${p.freeMid}"
    theme[free_end]="${p.freeEnd}"

    theme[cached_start]="${p.cachedStart}"
    theme[cached_mid]="${p.cachedMid}"
    theme[cached_end]="${p.cachedEnd}"

    theme[available_start]="${p.availableStart}"
    theme[available_mid]="${p.availableMid}"
    theme[available_end]="${p.availableEnd}"

    theme[used_start]="${p.usedStart}"
    theme[used_mid]="${p.usedMid}"
    theme[used_end]="${p.usedEnd}"

    theme[download_start]="${p.downloadStart}"
    theme[download_mid]="${p.downloadMid}"
    theme[download_end]="${p.downloadEnd}"

    theme[upload_start]="${p.uploadStart}"
    theme[upload_mid]="${p.uploadMid}"
    theme[upload_end]="${p.uploadEnd}"

    theme[process_start]="${p.processStart}"
    theme[process_mid]="${p.processMid}"
    theme[process_end]="${p.processEnd}"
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

      mkColorOpt =
        default: description:
        lib.mkOption {
          type = lib.types.str;
          inherit default description;
        };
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
                selectedFg = mkColorOpt "#111827" "Foreground hex color for selected rows.";
                warn = mkColorOpt "#FFB86B" "Warning/mid-gradient hex color.";
                err = mkColorOpt "#F43F5E" "Critical/end-gradient hex color.";

                tempStart = mkColorOpt "#38BDF8" "Temperature gradient start hex color.";
                tempMid = mkColorOpt "#FBBF24" "Temperature gradient mid hex color.";
                tempEnd = mkColorOpt "#EF4444" "Temperature gradient end hex color.";

                cpuStart = mkColorOpt "#38BDF8" "CPU gradient start hex color.";
                cpuMid = mkColorOpt "#FACC15" "CPU gradient mid hex color.";
                cpuEnd = mkColorOpt "#F43F5E" "CPU gradient end hex color.";

                freeStart = mkColorOpt "#10B981" "Free memory gradient start hex color.";
                freeMid = mkColorOpt "#4ADE80" "Free memory gradient mid hex color.";
                freeEnd = mkColorOpt "#BEF264" "Free memory gradient end hex color.";

                cachedStart = mkColorOpt "#6366F1" "Cached memory gradient start hex color.";
                cachedMid = mkColorOpt "#A855F7" "Cached memory gradient mid hex color.";
                cachedEnd = mkColorOpt "#F0ABFC" "Cached memory gradient end hex color.";

                availableStart = mkColorOpt "#0D9488" "Available memory gradient start hex color.";
                availableMid = mkColorOpt "#22D3EE" "Available memory gradient mid hex color.";
                availableEnd = mkColorOpt "#BAE6FD" "Available memory gradient end hex color.";

                usedStart = mkColorOpt "#FACC15" "Used memory gradient start hex color.";
                usedMid = mkColorOpt "#FB923C" "Used memory gradient mid hex color.";
                usedEnd = mkColorOpt "#EF4444" "Used memory gradient end hex color.";

                downloadStart = mkColorOpt "#3B82F6" "Download gradient start hex color.";
                downloadMid = mkColorOpt "#06B6D4" "Download gradient mid hex color.";
                downloadEnd = mkColorOpt "#67E8F9" "Download gradient end hex color.";

                uploadStart = mkColorOpt "#A855F7" "Upload gradient start hex color.";
                uploadMid = mkColorOpt "#EC4899" "Upload gradient mid hex color.";
                uploadEnd = mkColorOpt "#FB923C" "Upload gradient end hex color.";

                processStart = mkColorOpt "#38BDF8" "Process gradient start hex color.";
                processMid = mkColorOpt "#FACC15" "Process gradient mid hex color.";
                processEnd = mkColorOpt "#F43F5E" "Process gradient end hex color.";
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
