return {
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    ft = "markdown",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    opts = {
      legacy_commands = false,
      workspaces = {
        {
          name = "obsidian-note",
          path = "~/Documents/Obsidian-note",
        },
        {
          name = "blog-site-using-docusaurus",
          path = "~/Documents/blog-site-using-docusaurus",
        },
      },
    },
  },

  {
    "folke/zen-mode.nvim",
    cmd = "ZenMode",
    keys = {
      { "<leader>uz", "<cmd>ZenMode<cr>", desc = "Toggle Zen Mode" },
    },
    opts = {
      window = {
        width = 100,
      },
    },
  },

  {
    "folke/twilight.nvim",
    cmd = { "Twilight", "TwilightEnable", "TwilightDisable" },
    keys = {
      { "<leader>uZ", "<cmd>Twilight<cr>", desc = "Toggle Twilight" },
    },
    opts = {
      dimming = {
        alpha = 0.25,
      },
    },
  },

  {
    "bullets-vim/bullets.vim",
    ft = { "markdown", "text", "gitcommit" },
    init = function()
      vim.g.bullets_enabled_file_types = { "markdown", "text", "gitcommit" }
    end,
  },

  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters = opts.linters or {}
      opts.linters_by_ft = opts.linters_by_ft or {}

      opts.linters.textlint = {
        cmd = function()
          local local_bin = vim.fn.fnamemodify("./node_modules/.bin/textlint", ":p")
          if vim.uv.fs_stat(local_bin) then
            return local_bin
          end
          return "textlint"
        end,
        args = {
          "--format",
          "json",
          function()
            return vim.api.nvim_buf_get_name(0)
          end,
        },
        stdin = false,
        ignore_exitcode = true,
        stream = "stdout",
        parser = function(output, bufnr)
          local trimmed = vim.trim(output)
          if trimmed == "" then
            return {}
          end

          local decode_opts = { luanil = { object = true, array = true } }
          local ok, data = pcall(vim.json.decode, output, decode_opts)
          if not ok then
            return {
              {
                bufnr = bufnr,
                lnum = 0,
                col = 0,
                message = "textlint output parse error: " .. data,
                severity = vim.diagnostic.severity.ERROR,
                source = "textlint",
              },
            }
          end

          local diagnostics = {}
          for _, result in ipairs(data or {}) do
            for _, msg in ipairs(result.messages or {}) do
              local severity = vim.diagnostic.severity.WARN
              if msg.severity == 2 then
                severity = vim.diagnostic.severity.ERROR
              end

              table.insert(diagnostics, {
                lnum = msg.line and (msg.line - 1) or 0,
                col = msg.column and (msg.column - 1) or 0,
                end_lnum = msg.line and (msg.line - 1) or 0,
                end_col = msg.column and msg.column or 0,
                message = msg.message or "textlint",
                code = msg.ruleId,
                severity = severity,
                source = "textlint",
              })
            end
          end
          return diagnostics
        end,
      }

      opts.linters_by_ft.markdown = { "markdownlint-cli2", "textlint" }
      opts.linters_by_ft["markdown.mdx"] = { "markdownlint-cli2", "textlint" }
    end,
  },
}
