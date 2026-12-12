-- Async Runner for JS/TS
local M = {}

local state = { buf = nil, win = nil, job = nil, gen = 0 }

local function ensure_output()
  if not (state.buf and vim.api.nvim_buf_is_valid(state.buf)) then
    state.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[state.buf].bufhidden = "hide"
    vim.api.nvim_buf_set_name(state.buf, "node://output")
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = state.buf, nowait = true })
  end
  if not (state.win and vim.api.nvim_win_is_valid(state.win)) then
    state.win = vim.api.nvim_open_win(state.buf, false, { split = "below", win = -1, height = 12 })
    local wo = vim.wo[state.win]
    wo.number, wo.relativenumber, wo.signcolumn = false, false, "no"
    wo.winfixheight, wo.wrap, wo.spell = true, true, false
  end
end

local function scroll_end()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_set_cursor(state.win, { vim.api.nvim_buf_line_count(state.buf), 0 })
  end
end

local function append(text)
  if not vim.api.nvim_buf_is_valid(state.buf) then
    return
  end
  local lines = vim.split(text:gsub("\r", ""), "\n", { plain = true })
  local last = vim.api.nvim_buf_line_count(state.buf) - 1
  local col = #vim.api.nvim_buf_get_lines(state.buf, last, last + 1, true)[1]
  vim.api.nvim_buf_set_text(state.buf, last, col, last, col, lines)
  scroll_end()
end

function M.run()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return vim.notify("noderun: buffer has no file", vim.log.levels.WARN)
  end
  if vim.fn.mode():find("^[iR]") then
    vim.cmd.stopinsert()
  end
  vim.cmd("silent! update")

  if state.job then
    state.job:kill("sigterm")
    state.job = nil
  end
  state.gen = state.gen + 1
  local gen = state.gen

  ensure_output()
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, { "$ node " .. vim.fn.fnamemodify(file, ":t"), "" })

  local on_data = function(_, data)
    if data then
      vim.schedule(function()
        if gen == state.gen then
          append(data)
        end
      end)
    end
  end

  local start = vim.uv.hrtime()
  local ok, job = pcall(vim.system, { "node", file }, {
    cwd = vim.fs.dirname(file),
    stdout = on_data,
    stderr = on_data,
    text = true,
  }, function(res)
    vim.schedule(function()
      if gen ~= state.gen then
        return
      end
      state.job = nil
      local ms = (vim.uv.hrtime() - start) / 1e6
      local status = res.signal ~= 0 and ("signal " .. res.signal) or ("exit " .. res.code)
      append(string.format("\n[%s · %.0f ms]", status, ms))
    end)
  end)

  if not ok then
    append("noderun: failed to start node: " .. tostring(job))
    return
  end
  state.job = job
end

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("noderun", { clear = true }),
    pattern = { "javascript", "typescript" },
    callback = function(ev)
      vim.keymap.set({ "n", "i", "x" }, "<C-s>", M.run, { buffer = ev.buf, desc = "Save & run with node" })
    end,
  })
end

return M
