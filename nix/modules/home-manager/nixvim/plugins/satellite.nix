{ pkgs, ... }:

{
  extraPlugins = [
    {
      plugin = pkgs.vimPlugins.satellite-nvim;
      optional = true;
    }
  ];

  plugins.lz-n.plugins = [
    {
      __unkeyed-1 = "satellite.nvim";
      event = "DeferredUIEnter";
      after = ''
        function()
          require("satellite").setup({
            current_only = true,
            winblend = 0,
            excluded_filetypes = { "neo-tree", "help", "dashboard" },
            handlers = {
              gitsigns = { enable = false },
              marks = { enable = false },
              quickfix = { enable = false },
            },
          })
        end
      '';
    }
  ];

  highlightOverride = {
    SatelliteBackground.link = "Normal";
    SatelliteBar.bg = "#353B49";
    SatelliteCursor.fg = "#D8DEE9";
    SatelliteSearch.fg = "#D08770";
    SatelliteDiagnosticError.fg = "#BF616A";
    SatelliteDiagnosticWarn.fg = "#B48EAD";
    SatelliteDiagnosticInfo.fg = "#A3BE8C";
    SatelliteDiagnosticHint.fg = "#5E81AC";
  };
}
