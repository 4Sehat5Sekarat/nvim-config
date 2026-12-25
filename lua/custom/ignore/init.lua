-- Auto import every lua files on `custom_path` where `custom_path` used to be ignored on git
local custom_path = vim.fn.stdpath("config") .. "/lua/custom/ignore/lua/"
local files = vim.fn.globpath(custom_path, "*.lua", false, true)

for _, file in ipairs(files) do
  local name = vim.fn.fnamemodify(file, ":t:r")
  local ok, err = pcall(require, "custom.ignore.lua." .. name)
  if not ok then
    vim.notify("Load failed " .. name .. ": " .. err, vim.log.levels.WARN)
  end
end
