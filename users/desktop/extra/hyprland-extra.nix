{main, portrait}: ''
  hl.env("LIBVA_DRIVER_NAME", "nvidia")
  hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
  hl.config({ opengl = { nvidia_anti_flicker = true } })

  hl.monitor({ output = "${main.name}", mode = "${main.mode}", position = "0x0", scale = 1 })
  hl.monitor({ output = "${portrait.name}", mode = "${portrait.mode}", position = "2560x-820", scale = 1, transform = 3 })
  for id = 1, 10 do
      hl.workspace_rule({ workspace = tostring(id), monitor = "${main.name}" })
  end
  hl.workspace_rule({ workspace = "11", monitor = "${portrait.name}", persistent = true, default = true })
  hl.workspace_rule({ workspace = "r[11-11] w[tv1]", gaps_out = { top = 640, right = 10, bottom = 640, left = 10 } })
  hl.window_rule({ match = { class = "discord" }, monitor = "${portrait.name}" })
''
