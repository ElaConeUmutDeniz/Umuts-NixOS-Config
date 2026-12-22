{
  pkgs,
  lib,
  inputs,
  ...
}: {
  imports = [
    inputs.stylix.homeModules.stylix
  ];
  xdg.configFile."niri/config.kdl".source = ./config/niri-config.kdl;
  stylix = {
    enable = true;
    overlays.enable = false;
    base16Scheme = {
      # Revised Rose Pine. pkgs.base16-schemes' rose pine scheme is trash
      base00 = "191724";
      base01 = "26233a";
      base02 = "403d52";
      base03 = "6e6a86";
      base04 = "6e6a86";
      base05 = "e0def4";
      base06 = "e0def4";
      base07 = "e0def4";
      base08 = "eb6f92";
      base09 = "ebbcba";
      base0A = "f6c177";
      base0B = "31748f";
      base0C = "eb6f92";
      base0D = "ebbcba";
      base0E = "c4a7e7";
      base0F = "524f67";
    };
    fonts = {
      monospace.name = "Iosevka";
      serif.name = "Iosevka";
      sansSerif.name = "Iosevka";
      sizes = {
        applications = 11;
        desktop = 11;
        popups = 11;
        terminal = 11;
      };
    };
  };
  gtk = {
    enable = true;
    iconTheme = {
      name = "rose-pine-icon-theme";
      package = pkgs.rose-pine-icon-theme;
    };
  };
  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [
        "kitty.desktop"
      ];
    };
  };
  xdg.desktopEntries.flow-desktop = {
    name = "Flow";
    exec = "appimage-run /home/umut/Flow-Nightly_0.1.0-nightly.2125_linux-x64.AppImage"; # It has its own updater and doesn't have a package or flake.
    icon = "YouTube";
    type = "Application";
  };
  programs.git = {
    enable = true;
    settings = {
      user.name = "ElaConeUmutDeniz";
      user.email = "umutdeni@proton.me";
    };
  };
  stylix.targets.vscodium.enable = false;
  programs.vscodium = {
    enable = true;
    profiles.default.mutableUserSettings = true;
    profiles.default.extensions = with pkgs.nix-vscode-extensions.vscode-marketplace; [
      dbaeumer.vscode-eslint
      esbenp.prettier-vscode
      jnoortheen.nix-ide
      mvllow.rose-pine
      ritwickdey.liveserver
      saoudrizwan.claude-dev
      usernamehw.errorlens
      vue.volar
      ravenothere.rose-pine-symbols
      pkief.material-product-icons
    ];

    profiles.default.userSettings = {
      "[nix]" = {
        "editor.defaultFormatter" = "jnoortheen.nix-ide";
        "editor.formatOnSave" = true;
        "editor.quickSuggestions" = {
          "comments" = false;
          "other" = true;
          "strings" = true;
        };
        "editor.tabSize" = 2;
      };

      "[typescript]" = {
        "editor.defaultFormatter" = "esbenp.prettier-vscode";
      };

      "[typescriptreact]" = {
        "editor.defaultFormatter" = "esbenp.prettier-vscode";
      };

      "chat.titleBar.signIn.enabled" = false;
      "comments.openView" = "never";

      "editor.fontFamily" = "Iosevka";
      "editor.fontSize" = 15;
      "editor.minimap.enabled" = false;
      "editor.cursorStyle" = "block-outline";

      "files.exclude" = {
        "**/.env" = false;
        "**/.git" = false;
      };

      "nix.enableLanguageServer" = true;
      "nix.serverPath" = "nixd";
      "nix.serverSettings" = {
        "nixd" = {
          "formatting" = {
            "command" = ["alejandra"];
          };
          "options" = {
            "nixos" = {
              "expr" = "(import <nixpkgs/nixos> { configuration = /etc/nixos/configuration.nix; }).options";
            };
            "nixpkgs" = {
              "expr" = "import <nixpkgs> { }";
            };
          };
        };
      };

      "security.workspace.trust.untrustedFiles" = "open";
      "terminal.integrated.fontFamily" = "Iosevka";
      "terminal.integrated.enableImages" = true;
      "terminal.external.linuxExec" = "kitty";
      "terminal.integrated.fontSize" = 13;

      "workbench.editor.showTabs" = "none";
      "workbench.iconTheme" = "rose-pine-symbols";
      "workbench.activityBar.compact" = true;
      "workbench.activityBar.location" = "hidden";
      "workbench.tree.indent" = 10;
      "workbench.tree.renderIndentGuides" = "always";
      "workbench.colorTheme" = "Rosé Pine";
      "workbench.productIconTheme" = "material-product-icons";

      "telemetry.feedback.enabled" = false;
    };
  };
  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    autosuggestion.enable = true;
    initContent = ''fastfetch'';
    oh-my-zsh = {
      enable = true;
      theme = "jonathan";
      plugins = ["git"];
    };
    history = {
      size = 500000;
      save = 500000;
      append = true;
      share = true;
      extended = true;
    };
  };
  programs.kitty = {
    enable = true;
    settings = {
      background_opacity = lib.mkForce "0.85";
      enabled_layouts = "grid";
      cursor_text_color = "background";
      cursor_shape = "block";
      cursor_blink_interval = 0;
      cursor_trail = "1";
      custom_shaders = "cursor-trail-motion-blur";
    };
    shellIntegration.mode = "no-cursor";
    themeFile = "rose-pine";
  };
  programs.btop = {
    enable = true;
    settings = {
      theme_background = true;
    };
  };
  systemd.user.services.openmeteo-caching = {
    Unit.Description = "Update and cache weather data every 10 minutes";

    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.writeShellApplication {
        name = "openmeteo-caching";
        runtimeInputs = with pkgs; [curl jq bc];
        text = ''
          if json_data=$(curl -fsS "https://api.open-meteo.com/v1/forecast?latitude=41.0207&longitude=28.585&current=temperature_2m,relative_humidity_2m,is_day,precipitation,rain,wind_speed_10m,cloud_cover,weather_code&forecast_days=1"); then
              temperature=$(jq -r '.current.temperature_2m' <<< "$json_data")
              humidity=$(jq -r '.current.relative_humidity_2m' <<< "$json_data")
              precipitation=$(jq -r '.current.precipitation' <<< "$json_data")
              cloud_cover=$(jq -r '.current.cloud_cover' <<< "$json_data")
              rain=$(jq -r '.current.rain' <<< "$json_data")
              isDay=$(jq -r '.current.is_day' <<< "$json_data")
              weather_code=$(jq -r '.current.weather_code' <<< "$json_data")

              if [[ "$weather_code" == "95" || "$weather_code" == "96" || "$weather_code" == "99" ]]; then
                weather_emoji="⛈️"
              elif [[ "$weather_code" == "71" || "$weather_code" == "73" || "$weather_code" == "75" || "$weather_code" == "77" || "$weather_code" == "85" || "$weather_code" == "86" ]]; then
                if [[ "$isDay" == "0" ]]; then
                  weather_emoji=" "
                else
                  weather_emoji="❄️"
                fi
              elif (( $(echo "$cloud_cover > 80" | bc -l) )); then
                weather_emoji="☁️"
              elif (( $(echo "$cloud_cover > 30" | bc -l) )); then
                if [[ "$isDay" == "0" ]]; then
                  weather_emoji=" "
                else
                  weather_emoji="⛅"
                fi
              elif (( $(echo "$precipitation > 0.1 && $precipitation < 1" | bc -l) )); then
                weather_emoji="🌦️"
              elif (( $(echo "$rain > 0" | bc -l) )); then
                weather_emoji="🌧️"
              else
                if [[ "$isDay" == "0" ]]; then
                  weather_emoji="🌙"
                else
                  weather_emoji="☀️"
                fi
              fi

              echo "$weather_emoji" "$temperature"°C  "$humidity"% 💧️> .cache/weather
            else
              echo "Forecast request failed"
            fi
        '';
      }}/bin/openmeteo-caching";
    };
  };
  systemd.user.timers.openmeteo-caching = {
    Unit.Description = "Refresh ";

    Timer = {
      OnBootSec = "1min";
      OnUnitActiveSec = "10min";
      Unit = "openmeteo-caching.service";
    };

    Install.WantedBy = ["timers.target"];
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        source = "/etc/nixos/porsche.png";
        width = 60; #Slightly under 64
      };
      display = {
        separator = " ";
        color = "magenta";
        bar = {
          width = 10;
          border = {
            left = " ";
            right = "";
          };
          color = {
            elapsed = "light_magenta";
            total = "light_black";
          };
          char = {
            elapsed = "██";
            total = "░";
          };
        };
        percent = {
          type = 2;
        };
      };
      modules = [
        {
          type = "separator";
          string = " ";
        }
        {
          type = "os";
          key = "{#white}┌{#keys}  ";
          format = "{name} {version}";
        }
        {
          type = "cpu";
          key = "{#white}│{#keys}  ";
          format = "{name}";
        }
        {
          type = "memory";
          key = "{#white}│{#keys}  ";
          format = "{used} / {total} {percentage-bar}";
        }
        {
          type = "gpu";
          key = "{#white}│{#keys}  ";
        }
        {
          type = "disk";
          key = "{#white}└{#keys}  ";
          format = "{size-used} / {size-total} {size-percentage-bar}";
        }
        {
          type = "separator";
          string = " ";
        }
        {
          type = "kernel";
          key = "{#white}┌{#keys}  ";
          format = "{release}";
        }
        {
          type = "wm";
          key = "{#white}│{#keys}  ";
          format = "{pretty-name}";
        }
        {
          type = "font";
          key = "{#white}│{#keys}  ";
        }
        {
          type = "packages";
          key = "{#white}│{#keys}  ";
        }
        {
          type = "command";
          key = "{#white}└{#keys}  ";
          text = "cat ~/.cache/weather";
        }
      ];
    };
  };
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "Iosevka:size=11";
        terminal = "kitty";
        prompt = " ";
        width = 43;
        icon-theme = "rose-pine";
        filter-desktop = "yes";
      };
      border = {
        selection-radius = 10;
      };
    };
  };
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "yaz";
    settings = {
      mgr = {
        show_hidden = true;
      };
    };
  };
  programs.micro = {
    enable = true;
  };
  programs.cava = {
    enable = true;
  };
  programs.fzf = {
    enable = true;
  };
  programs.bat = {
    enable = true;
  };
  stylix.targets.cava.rainbow.enable = true;
  home.stateVersion = "26.05";

  home.pointerCursor = {
    enable = true;
    package = pkgs.rose-pine-cursor;
    name = "BreezeX-RosePine-Linux";
    gtk.enable = true;
  };
  home.sessionVariables = {
    EDITOR = "micro";
  };
  home.packages = [inputs.quadra.packages.${pkgs.stdenv.hostPlatform.system}.quadra];
}
