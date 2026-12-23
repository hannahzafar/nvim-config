return {
	"coffebar/neovim-project",
	opts = {
		projects = {
			-- define project roots
			"/discover/nobackup/hzafar/tools-team-misc/projects/EarthNow/",
			"/discover/nobackup/hzafar/EarthNow/",
			"/gpfsm/dswdev/gmao-tools/Visualization/",
			"/discover/nobackup/hzafar/AerosolObsViz/",
			"/discover/nobackup/hzafar/ghgc/CDSE-tropomi/",
			"/discover/nobackup/hzafar/tools-team-misc/jardizzo/projects/ObsCoverage",
			"/gpfsm/dhome/hzafar/.config/nvim/",
			"/home/wputman/IDL_BASE",
		},
		last_session_on_startup = false,
		dashboard_mode = true,
		picker = {
			type = "snacks",
			opts = {
				-- Customize how each project entry is displayed in the Snacks list
				format = function(item, picker)
					local path = item.file or item.text or ""
					-- Extract just the folder/project name
					local name = vim.fn.fnamemodify(path, ":t")
					-- Shorten the full path (e.g., ~/projects/my-app)
					local short_path = vim.fn.fnamemodify(path, ":~")

					return {
						{ name, "SnacksPickerLabel" },
						{ "  " .. short_path, "SnacksPickerComment" },
					}
				end,
				layout = {
					preset = "default",
					layout = {
						[2] = {
							win = "preview",
							width = 0.4, -- Preview width (0.4 = 40% of picker; search/list gets the remaining 60%)
						},
					},
				},
			},
		},
	},
	init = function()
		-- enable saving the state of plugins in the session
		vim.opt.sessionoptions:append("globals") -- save global variables that start with an uppercase letter and contain at least one lowercase letter.
	end,
	dependencies = {
		{ "nvim-lua/plenary.nvim" },
		{ "Shatur/neovim-session-manager" },
	},
	lazy = false,
	priority = 100,
	keys = {
		{ "<leader>pf", ":NeovimProjectDiscover<CR>", desc = "Find Projects" },
		{ "<leader>ph", ":NeovimProjectHistory<CR>", desc = "Project History" },
		{ "<leader>pr", ":NeovimProjectLoadRecent<CR>", desc = "Project Load Recent" },
	},
}
