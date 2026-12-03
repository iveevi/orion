local scheme = require("scheme")

local palettes = {
	dark = {
		bg = "#141417",
		mantle = "#141417",
		plate = "#2e2e34",
		seam = "#353538",
		overlay = "#5c5c62",
		ink = "#a9aea8",
		faint = "#6f7873",
		comment = "#63636a",
		punct = "#6f7873",
		string = "#7bb68d",
		func = "#5f9a92",
		keyword = "#538a97",
		type = "#456b80",
		flow = "#bd6c63",
		amber = "#ab7c52",
	},
	light = {
		bg = "#f6efe0",
		mantle = "#ece5d7",
		plate = "#dcd4c3",
		seam = "#cac4b8",
		overlay = "#9a958a",
		ink = "#2e2e34",
		faint = "#6c6a72",
		comment = "#8a8890",
		punct = "#6c6a72",
		string = "#4f8a60",
		func = "#3f7a72",
		keyword = "#3b6f7c",
		type = "#3a5a6d",
		flow = "#a1524a",
		amber = "#9a6a1e",
	},
}

local background = vim.o.background == "light" and "light" or "dark"
scheme.build("venus", palettes[background], background)
