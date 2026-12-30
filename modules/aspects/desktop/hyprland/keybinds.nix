{
  hayes.hyprland-keybinds = {
    mainMod ? "SUPER",
    terminal ? "ghostty",
    launcher ? "fuzzel",
    fileManager ? "nautilus",
    logout ? "hyprctl dispatch 'hl.dsp.exit()'",
    ...
  }: {
    homeManager = {
      # Plain Lua, following Hyprland's example config
      wayland.windowManager.hyprland.extraConfig = ''
        local mod = ${builtins.toJSON mainMod}
        local exec = hl.dsp.exec_cmd

        hl.bind(mod .. " + RETURN", exec(${builtins.toJSON terminal}))
        hl.bind(mod .. " + D", exec(${builtins.toJSON launcher}))
        hl.bind(mod .. " + E", exec(${builtins.toJSON fileManager}))
        hl.bind(mod .. " + L", exec("hyprlock"))
        hl.bind(mod .. " + SHIFT + E", exec(${builtins.toJSON logout}))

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
}
