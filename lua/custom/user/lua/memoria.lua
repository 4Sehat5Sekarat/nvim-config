-- Used to create daily notes
-- export MEMORIA_PATH to change the notes directory
-- export MEMORIA_TEMPLATE to change the template path
-- my example template like this
--
--###############
--#---
--#tags:
--#  - Memoria
--#date: { { date:%Y-%m-%d } }
--#---
--###############

local memoria_path = vim.fn.expand(os.getenv("MEMORIA_PATH") or "~/Documents/Notebooks/Memoria/")
if memoria_path:sub(-1) ~= "/" then
  memoria_path = memoria_path .. "/"
end
local memoria_template = vim.fn.expand(os.getenv("MEMORIA_TEMPLATE") or (memoria_path .. "MemoriaTemplate.md"))

local PLACEHOLDER = "{%s*{%s*(%w+)%s*:%s*([^}]-)%s*}%s*}"

local function memoria_build(time)
  local ok, lines = pcall(vim.fn.readfile, memoria_template)
  if not ok then
    lines = {}
  end

  local resolvers = {
    date = function(fmt)
      return os.date(fmt, time)
    end,
  }

  for i, line in ipairs(lines) do
    lines[i] = line:gsub(PLACEHOLDER, function(key, fmt)
      local resolve = resolvers[key]
      if not resolve then
        return nil -- unknown key: keep the original text
      end
      return resolve(fmt)
    end)
  end

  return lines
end

vim.api.nvim_create_user_command("Memoria", function()
  if vim.fn.isdirectory(memoria_path) == 0 then
    vim.notify("Memoria: directory not found: " .. memoria_path, vim.log.levels.ERROR)
    return
  end

  if vim.fn.filereadable(memoria_template) == 0 then
    vim.notify("Memoria: template not found: " .. memoria_template, vim.log.levels.ERROR)
    return
  end

  local time = os.time()
  local dir = memoria_path .. os.date("%Y", time) .. "/" .. os.date("%m", time) .. "/"
  local file = dir .. os.date("%Y%m%d", time) .. ".md"

  vim.fn.mkdir(dir, "p")
  local is_new = not vim.uv.fs_stat(file)

  vim.cmd("edit " .. vim.fn.fnameescape(file))
  if is_new then
    vim.api.nvim_buf_set_lines(0, 0, 0, false, memoria_build(time))
  end
  vim.bo.filetype = "markdown"
end, {})
