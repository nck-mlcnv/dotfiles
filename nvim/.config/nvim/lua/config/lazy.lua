-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { },
  -- automatically check for plugin updates; lazy's own notification is off
  -- because it repeats on every start, see notify_new_updates() below
  checker = { enabled = true, notify = false },
})

-- lazy.nvim only remembers which updates it already reported for the current
-- session, so every start announces all still-pending updates again. Keep the
-- announced ones (plugin -> target commit) in a state file and only notify
-- about updates that weren't shown before.
local notified_file = vim.fn.stdpath("state") .. "/lazy/notified-updates.json"

local function notify_new_updates()
  local ok, notified = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(notified_file), "\n"))
  end)
  if not ok or type(notified) ~= "table" then
    notified = {}
  end

  local pending, lines = {}, {}
  for _, plugin in ipairs(require("lazy").plugins()) do
    local updates = plugin._.updates
    if updates then
      local target = updates.to.commit or ""
      pending[plugin.name] = target
      if notified[plugin.name] ~= target then
        table.insert(lines, "- **" .. plugin.name .. "**")
      end
    end
  end

  -- Only pending updates are kept, so once a plugin is updated, its next
  -- update gets announced again.
  vim.fn.mkdir(vim.fs.dirname(notified_file), "p")
  vim.fn.writefile({ vim.json.encode(pending) }, notified_file)

  if #lines > 0 then
    table.insert(lines, 1, "# Plugin Updates")
    vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "lazy.nvim" })
  end
end

-- Both events fire after lazy refreshed the pending updates: LazyCheck after a
-- remote check, LazyLog after the local check on start (when the last remote
-- check is less than an hour old). LazyUpdate/LazySync prune updated plugins.
vim.api.nvim_create_autocmd("User", {
  pattern = { "LazyCheck", "LazyLog", "LazyUpdate", "LazySync" },
  callback = notify_new_updates,
})
