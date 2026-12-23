-- Strip comments using the Treesitter parser, so string contents are never touched.
local M = {}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO)
end

-- Returns the list of {sr, sc, er, ec} (0-based, end exclusive) for every comment node in `bufnr`.
local function comment_ranges(bufnr)
  local parser = vim.treesitter.get_parser(bufnr)
  local lang = parser:lang()
  local query = vim.treesitter.query.get(lang, "highlights")
  if not query then
    return nil
  end
  local tree = parser:parse()[1]
  local ranges = {}
  for id, node in query:iter_captures(tree:root(), bufnr) do
    local name = query.captures[id]
    if name == "comment" or name:match("^comment%.") then
      local sr, sc, er, ec = node:range()
      ranges[#ranges + 1] = { sr, sc, er, ec }
    end
  end
  return ranges
end

-- Removes every comment in the buffer. Lines that only held a comment are deleted;
-- other lines keep their code. Blank lines that were already there are not touched.
function M.strip_buffer(bufnr)
  bufnr = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
  local ok, ranges = pcall(comment_ranges, bufnr)
  if not ok or ranges == nil then
    notify("No Treesitter parser/highlights for this filetype: " .. vim.bo[bufnr].filetype, vim.log.levels.WARN)
    return
  end
  if #ranges == 0 then
    notify("No comments found")
    return
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  -- Apply from the end so earlier coordinates stay valid.
  table.sort(ranges, function(a, b)
    if a[1] ~= b[1] then return a[1] > b[1] end
    return a[2] > b[2]
  end)

  -- Drop duplicate and overlapping captures so no text is cut twice.
  local seen, unique = {}, {}
  for _, r in ipairs(ranges) do
    local key = table.concat(r, ",")
    if not seen[key] then
      seen[key] = true
      unique[#unique + 1] = r
    end
  end
  ranges = {}
  local prev_sr, prev_sc = math.huge, math.huge
  for _, r in ipairs(unique) do
    local er, ec = r[3], r[4]
    if er < prev_sr or (er == prev_sr and ec <= prev_sc) then
      ranges[#ranges + 1] = r
      prev_sr, prev_sc = r[1], r[2]
    end
  end

  for _, r in ipairs(ranges) do
    local sr, sc, er, ec = r[1], r[2], r[3], r[4]
    local first = lines[sr + 1] or ""
    local last = lines[er + 1] or ""
    local before = first:sub(1, sc)
    local after = last:sub(ec + 1)
    local merged = before .. after
    if merged:match("^%s*$") then
      -- The comment was alone on its line(s): drop them.
      for _ = sr, er do table.remove(lines, sr + 1) end
    else
      for _ = sr, er do table.remove(lines, sr + 1) end
      table.insert(lines, sr + 1, (merged:gsub("%s+$", "")))
    end
  end

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  notify(("Removed %d comment(s)"):format(#ranges))
end

return M
