{
  hayes.hyprland-session = {
    mainMod ? "SUPER",
    terminal ? "ghostty",
    launcher ? "fuzzel",
    fileManager ? "nautilus",
    monitors ? [
      {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      }
    ],
    extraSettings ? {},
    ...
  }: {
    homeManager = {lib, ...}: let
      env = name: value: {_args = [name value];};

      bezier = name: x1: y1: x2: y2: {
        _args = [
          name
          {
            type = "bezier";
            points = [[x1 y1] [x2 y2]];
          }
        ];
      };

      animation = leaf: speed: bezier: {
        inherit leaf speed bezier;
        enabled = true;
      };
      styled = leaf: speed: bezier: style:
        animation leaf speed bezier // {inherit style;};
    in {
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        systemd.enable = true;
        xwayland.enable = true;

        # Each attribute becomes an hl.<name>(...) call
        settings = lib.recursiveUpdate {
          monitor = monitors;

          env = [
            (env "XCURSOR_SIZE" "24")
            (env "HYPRCURSOR_SIZE" "24")
            (env "MOZ_ENABLE_WAYLAND" "1")
            (env "NIXOS_OZONE_WL" "1")
          ];

          config = {
            input = {
              kb_layout = "us";
              follow_mouse = 1;
              sensitivity = 0;
              touchpad = {
                natural_scroll = true;
                disable_while_typing = true;
                tap_to_click = true;
              };
            };

            general = {
              gaps_in = 5;
              gaps_out = 20;
              border_size = 2;
              col = {
                active_border = {
                  colors = ["rgba(89b4faee)" "rgba(cba6f7ee)"];
                  angle = 45;
                };
                inactive_border = "rgba(1e1e2eaa)";
              };
              layout = "dwindle";
              resize_on_border = true;
              allow_tearing = false;
            };

            decoration = {
              rounding = 10;
              active_opacity = 1.0;
              inactive_opacity = 0.95;
              blur = {
                enabled = true;
                size = 6;
                passes = 2;
                new_optimizations = true;
                ignore_opacity = true;
              };
              shadow = {
                enabled = true;
                range = 8;
                render_power = 2;
                color = "rgba(00000055)";
              };
            };

            animations.enabled = true;

            dwindle.preserve_split = true;

            master.new_status = "master";

            misc = {
              disable_hyprland_logo = true;
              disable_splash_rendering = true;
              force_default_wallpaper = 0;
            };
          };

          curve = [
            (bezier "easeOutQuint" 0.23 1 0.32 1)
            (bezier "easeInOutCubic" 0.65 0.05 0.36 1)
            (bezier "linear" 0 0 1 1)
            (bezier "almostLinear" 0.5 0.5 0.75 1.0)
            (bezier "quick" 0.15 0 0.1 1)
          ];

          animation = [
            (animation "global" 10 "default")
            (animation "border" 5.39 "easeOutQuint")
            (animation "windows" 4.79 "easeOutQuint")
            (styled "windowsIn" 4.1 "easeOutQuint" "popin 87%")
            (styled "windowsOut" 1.49 "linear" "popin 87%")
            (animation "fadeIn" 1.73 "almostLinear")
            (animation "fadeOut" 1.46 "almostLinear")
            (animation "fade" 3.03 "quick")
            (animation "layers" 3.81 "easeOutQuint")
            (styled "layersIn" 4 "easeOutQuint" "fade")
            (styled "layersOut" 1.5 "linear" "fade")
            (styled "workspaces" 1.94 "almostLinear" "fade")
            (styled "workspacesIn" 1.21 "almostLinear" "fade")
            (styled "workspacesOut" 1.94 "almostLinear" "fade")
          ];
        }
        extraSettings;

        # Plain Lua, following Hyprland's example config
        extraConfig = ''
          local mod = ${builtins.toJSON mainMod}
          local exec = hl.dsp.exec_cmd

          hl.bind(mod .. " + RETURN", exec(${builtins.toJSON terminal}))
          hl.bind(mod .. " + D", exec(${builtins.toJSON launcher}))
          hl.bind(mod .. " + E", exec(${builtins.toJSON fileManager}))
          hl.bind(mod .. " + L", exec("hyprlock"))
          hl.bind(mod .. " + SHIFT + E", hl.dsp.exit())

          hl.bind(mod .. " + Q", hl.dsp.window.close())
          hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
          hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
          hl.bind(mod .. " + P", hl.dsp.window.pseudo())
          hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))

          for _, direction in ipairs({ "left", "right", "up", "down" }) do
            hl.bind(mod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
            hl.bind(mod .. " + SHIFT + " .. direction, hl.dsp.window.move({ direction = direction }))
          end

          for i = 1, 10 do
            local key = i % 10 -- workspace 10 is on key 0
            hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
            hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
          end

          hl.bind("PRINT", exec('grim -g "$(slurp)" - | wl-copy'))
          hl.bind(mod .. " + PRINT", exec("grim - | wl-copy"))
          hl.bind(mod .. " + SHIFT + S", exec('grim -g "$(slurp)" - | wl-copy'))

          hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
          hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

          local held = { locked = true, repeating = true }
          hl.bind("XF86AudioRaiseVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), held)
          hl.bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
          hl.bind("XF86AudioMute", exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), held)
          hl.bind("XF86AudioMicMute", exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), held)
          hl.bind("XF86MonBrightnessUp", exec("brightnessctl s 10%+"), held)
          hl.bind("XF86MonBrightnessDown", exec("brightnessctl s 10%-"), held)

          local locked = { locked = true }
          hl.bind("XF86AudioNext", exec("playerctl next"), locked)
          hl.bind("XF86AudioPause", exec("playerctl play-pause"), locked)
          hl.bind("XF86AudioPlay", exec("playerctl play-pause"), locked)
          hl.bind("XF86AudioPrev", exec("playerctl previous"), locked)
        '';
      };
    };
  };
}
