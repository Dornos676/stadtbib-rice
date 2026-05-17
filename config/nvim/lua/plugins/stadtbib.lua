-- Stadtbib color scheme + tweaks for LazyVim
return {
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {
            style = "night",
            transparent = true,
            terminal_colors = true,
            styles = {
                comments = { italic = true },
                keywords = { italic = true },
                sidebars = "transparent",
                floats = "transparent",
            },
            on_colors = function(c)
                c.cyan    = "#00d4e8"
                c.teal    = "#26c6da"
                c.blue    = "#5bc8f5"
                c.bg      = "#0a1628"
                c.bg_dark = "#070e1a"
                c.border  = "#00d4e8"
            end,
        },
        config = function(_, opts)
            require("tokyonight").setup(opts)
            vim.cmd("colorscheme tokyonight-night")
        end,
    },
    {
        "nvim-lualine/lualine.nvim",
        opts = {
            options = {
                theme = "tokyonight",
                component_separators = { left = "", right = "" },
                section_separators   = { left = "", right = "" },
                globalstatus = true,
            },
        },
    },
    {
        "akinsho/bufferline.nvim",
        opts = {
            options = {
                separator_style = "slant",
            },
        },
    },
}
