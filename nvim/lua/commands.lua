-- カスタムコマンドパレット
vim.api.nvim_create_user_command("CommandPalette", function()
  local cmds = vim.api.nvim_get_commands({})
  local items = {}
  for name, cmd in pairs(cmds) do
    local desc = cmd.desc or cmd.definition or ""
    table.insert(items, { name = name, desc = desc })
  end
  table.sort(items, function(a, b) return a.name < b.name end)

  local display = vim.tbl_map(function(item)
    return string.format("%-35s %s", item.name, item.desc)
  end, items)

  require("fzf-lua").fzf_exec(display, {
    prompt = "Commands> ",
    actions = {
      ["default"] = function(selected)
        local name = vim.trim(selected[1]):match("^(%S+)")
        vim.schedule(function() vim.cmd(name) end)
      end,
    },
  })
end, { desc = "Command palette" })

vim.keymap.set("n", "<leader>p", "<cmd>CommandPalette<cr>", { desc = "Command palette" })

vim.api.nvim_create_user_command("CopyFilePath", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  vim.notify("Copied: " .. path)
end, { desc = "Copy current file path to clipboard" })

vim.api.nvim_create_user_command("CopyFileName", function()
  local name = vim.fn.expand("%:t")
  vim.fn.setreg("+", name)
  vim.notify("Copied: " .. name)
end, { desc = "Copy current file name to clipboard" })
