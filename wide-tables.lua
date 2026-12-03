--[[
wide-tables.lua: makes cash-flow style tables easier to read.

* Tables with 7 or more columns are treated as "wide":
  - Website: smaller font, right-aligned figures, allowed to extend into the
    right-hand margin (the page contents list hides while the table is in
    view), and scrolls sideways on narrow screens.
  - PDF: smaller font, tighter spacing, each column sized to its longest
    figure with headings allowed to wrap. A table that still cannot fit the
    page width is turned sideways onto a landscape page.
* Cells whose value is negative (starting with a minus sign) are marked so
  that the website can show them in red.
]]

local WIDE = 7
local MINUS = "\u{2212}"

-- PDF layout estimates (millimetres)
local TEXT_WIDTH = 160        -- A4 with 25 mm margins
local LANDSCAPE_WIDTH = 240   -- usable width of a sideways A4 page
local CHAR_MM = { footnotesize = 1.85, scriptsize = 1.6 }  -- generous: bold figures are wide
local PAD_MM = 2.2            -- column padding (2 x 3pt)
local LABEL_MAX_CHARS = 22    -- longer row labels wrap

local function is_negative(cell)
  local text = pandoc.utils.stringify(cell.contents)
  return text:sub(1, #MINUS) == MINUS or text:match("^%-%s?[£%d]") ~= nil
end

local function each_body_row(tbl, fn)
  for _, body in ipairs(tbl.bodies) do
    for _, row in ipairs(body.body) do fn(row) end
  end
end

local function mark_negatives(tbl)
  local function mark(row)
    for _, cell in ipairs(row.cells) do
      if is_negative(cell) then cell.attr.classes:insert("neg") end
    end
  end
  for _, row in ipairs(tbl.head.rows) do mark(row) end
  each_body_row(tbl, mark)
end

-- Longest body-cell text in each column (headings may wrap, so ignored).
local function column_chars(tbl)
  local n = #tbl.colspecs
  local chars = {}
  for i = 1, n do chars[i] = 1 end
  each_body_row(tbl, function(row)
    for i, cell in ipairs(row.cells) do
      if i <= n then
        local len = utf8.len(pandoc.utils.stringify(cell.contents)) or 1
        if len > chars[i] then chars[i] = len end
      end
    end
  end)
  -- Headings may wrap between words, but never inside a word.
  for _, row in ipairs(tbl.head.rows) do
    for i, cell in ipairs(row.cells) do
      if i <= n then
        for word in pandoc.utils.stringify(cell.contents):gmatch("%S+") do
          local len = utf8.len(word) or 1
          if len > chars[i] then chars[i] = len end
        end
      end
    end
  end
  chars[1] = math.min(chars[1], LABEL_MAX_CHARS)
  return chars
end

local function layout_latex(tbl)
  local ncols = #tbl.colspecs
  local chars = column_chars(tbl)

  local function needed(size)
    local total = 0
    for i = 1, ncols do total = total + chars[i] * CHAR_MM[size] + PAD_MM end
    return total
  end

  local size, page_width, landscape = "footnotesize", TEXT_WIDTH, false
  if needed("footnotesize") > TEXT_WIDTH then
    size = "scriptsize"
    if needed("scriptsize") > TEXT_WIDTH then
      size, page_width, landscape = "footnotesize", LANDSCAPE_WIDTH, true
      if needed("footnotesize") > LANDSCAPE_WIDTH then size = "scriptsize" end
    end
  end

  -- Column widths as fractions of the line width; the label column is left
  -- aligned and the figures are right aligned.
  local total = needed(size)
  local scale = math.min(1, page_width / total) * (total / page_width)
  for i = 1, ncols do
    local w = (chars[i] * CHAR_MM[size] + PAD_MM) / total * scale
    local align = (i == 1) and pandoc.AlignLeft or pandoc.AlignRight
    tbl.colspecs[i] = { align, w }
  end

  local parts = {
    pandoc.RawBlock("latex", "\\begingroup\\" .. size .. "\\setlength{\\tabcolsep}{3pt}"),
    tbl,
    pandoc.RawBlock("latex", "\\endgroup"),
  }
  return parts, landscape
end

local function is_caption(block)
  return block and block.t == "Para"
    and pandoc.utils.stringify(block):match("^Table %d") ~= nil
end

-- Work on whole lists of blocks so that, when a table is turned sideways,
-- the caption paragraph just before it can go onto the same page.
function Blocks(blocks)
  local out = pandoc.Blocks({})
  for _, block in ipairs(blocks) do
    if block.t == "Table" then
      mark_negatives(block)
      if #block.colspecs < WIDE then
        out:insert(block)
      elseif quarto.doc.is_format("latex") then
        local parts, landscape = layout_latex(block)
        if landscape then
          -- the caption paragraph just before the table moves onto the
          -- sideways page with it, at normal text size
          if is_caption(out[#out]) then
            table.insert(parts, 1, table.remove(out))
          end
          table.insert(parts, 1, pandoc.RawBlock("latex", "\\begin{landscape}"))
          table.insert(parts, pandoc.RawBlock("latex", "\\end{landscape}"))
        end
        out:extend(parts)
      else
        out:insert(pandoc.Div({ block },
          pandoc.Attr("", { "wide-table", "column-page-right" })))
      end
    else
      out:insert(block)
    end
  end
  return out
end
