{ pkgs, ... }:

{
  extraPlugins = [
    {
      plugin = pkgs.vimPlugins.nvim-scrollbar;
      optional = true;
    }
  ];
  plugins.lz-n.plugins = [
    {
      __unkeyed-1 = "nvim-scrollbar";
      event = "DeferredUIEnter";
      after = ''
        function()
          require("scrollbar").setup({
            exclude = {
              buftypes = { "terminal", "nofile" },
              filetypes = { "neo-tree", "help", "dashboard" },
            },
            providers = {
              cursor = true,
              diagnostic = true,
              gitsigns = false,
              marks = false,
              search = true,
            },
            marks = {
              Search = { highlight = { fg = "#d08770" } },
              Error = { highlight = { fg = "#bf616a" } },
              Warn = { highlight = { fg = "#B48EAD" } },
              Info = { highlight = { fg = "#A3BE8C" } },
              Hint = { highlight = { fg = "#5E81AC" } },
              Misc = { highlight = { fg = "#EBCB8B" } },
            },
            scrollbar = {
              visibility = "active",
              thumb = { highlight = { bg = "#3b4252" } },
              throttle_ms = 100,
              events = {
                "BufWinEnter",
                "TabEnter",
                "TermEnter",
                "WinEnter",
                "CmdwinLeave",
                "TextChanged",
                "DiagnosticChanged",
                "VimResized",
                "WinScrolled",
              },
            },
          })
        end
      '';
    }
  ];
}
