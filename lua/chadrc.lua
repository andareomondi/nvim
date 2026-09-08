local M = {}

M.base46 = {
  theme = "catppuccin",
  -- transparency = true,

  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
  },
}

M.nvdash = {
  load_on_startup = true,
  header = {
    "    █████╗ ███╗   ██╗██████╗  █████╗ ██████╗ ███████╗",
    "   ██╔══██╗████╗  ██║██╔══██╗██╔══██╗██╔══██╗██╔════╝",
    "   ███████║██╔██╗ ██║██║  ██║███████║██████╔╝█████╗  ",
    "   ██╔══██║██║╚██╗██║██║  ██║██╔══██║██╔══██╗██╔══╝  ",
    "   ██║  ██║██║ ╚████║██████╔╝██║  ██║██║  ██║███████╗",
    "   ╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝",
    "Time for grinding",
    "-- Nobody cares --",
    "    ",
  },
}

M.ui = {
  tabufline = {
    lazyload = false,
  },
}

return M
