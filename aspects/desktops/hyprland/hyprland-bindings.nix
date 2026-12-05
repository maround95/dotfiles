# Lua fragment appended by hyprland-home.nix, preserving its module merge order.
''
  hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
  hl.bind("SUPER + F", hl.dsp.exec_cmd("firefox"))
  hl.bind("SUPER + Q", hl.dsp.window.close())

  hl.bind("SUPER + S", hl.dsp.workspace.toggle_special())
  hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special" }))

  for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
  end

  for i = 1, 9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
  end

  hl.bind("ALT + Return", hl.dsp.window.fullscreen())
  hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
  hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

  hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
  hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl pause"))
  hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
  hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
''
