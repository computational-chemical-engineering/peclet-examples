--[[
  Put a dated note at the top of a page whose results are to be recomputed, so that a reader knows it
  before the numbers are replaced.

  A filter and not a line in the .qmd for the reason given in _download-badge.lua: a freeze is keyed on
  the md5 of the .qmd, so an edited page would be executed again. This runs at render time; no page source
  changes and no freeze is touched.

  Remove the entry of a page in the commit that brings its new freeze, and the filter with the last entry.
]]

local HALF_CELL = "each grain reads the gas velocity half a grid cell away from its own position"
local SLEEPING = "grains at rest could ignore the gas"
local AGAIN = "They will be computed again with corrected versions; please do not rely on their numbers until then"

local NOTES = {
  ["fluidized-bed"] = "In the runs on this page " .. HALF_CELL .. ". In the small bed, moreover, " .. SLEEPING
    .. ", and the gas is far faster than fluidization needs. " .. AGAIN
    .. ", which includes the comparison with the X-ray measurement.",
  ["bidisperse-segregation"] = "In the runs on this page " .. HALF_CELL .. ", and " .. SLEEPING .. ". " .. AGAIN .. ".",
  ["single-bubble-injection"] = "In the runs on this page " .. HALF_CELL .. ", and " .. SLEEPING .. ". " .. AGAIN .. ".",
  ["hcs-clustering"] = "In the runs with gas on this page " .. HALF_CELL .. ". " .. AGAIN
    .. ". The runs without gas are not affected.",
}

-- The directory name of the page being rendered, e.g. "fluidized-bed".
local function page_slug()
  local input = quarto.doc.input_file or ""
  return input:match("([^/\\]+)[/\\][^/\\]+$")
end

function Pandoc(doc)
  local note = NOTES[page_slug() or ""]
  if not note or not quarto.doc.is_format("html") then
    return nil
  end
  local callout = quarto.Callout({
    type = "warning",
    title = "To be recomputed (December 2026)",
    content = pandoc.read(note, "markdown").blocks,
  })  -- returns two values: insert takes the first
  doc.blocks:insert(1, callout)
  return doc
end
