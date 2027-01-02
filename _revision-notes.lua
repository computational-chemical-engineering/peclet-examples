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
local function sliding(version)
  return "The runs on this page were made with " .. version .. ", in which grains that slide on each other under gravity feel too much friction. "
end

local NOTES = {
  ["fluidized-bed"] = "In the runs on this page " .. HALF_CELL .. ". In the small bed, moreover, " .. SLEEPING
    .. ", and the gas is far faster than fluidization needs. " .. AGAIN
    .. ", which includes the comparison with the X-ray measurement.",
  ["bidisperse-segregation"] = "In the runs on this page " .. HALF_CELL .. ", and " .. SLEEPING .. ". " .. AGAIN .. ".",
  ["single-bubble-injection"] = "In the runs on this page " .. HALF_CELL .. ", and " .. SLEEPING .. ". " .. AGAIN .. ".",
  ["hcs-clustering"] = "In the runs with gas on this page " .. HALF_CELL .. ". " .. AGAIN
    .. ". The runs without gas are not affected.",
  ["tumbling-cubes"] = sliding("peclet.dem 1.0.0") .. "The slope of the cubes in the drum is probably too steep. " .. AGAIN .. ".",
  ["rotating-drum"] = sliding("peclet.dem 1.0.0") .. "In two other drums of spheres the slope came out 3 to 7 degrees too steep with this version; for this page it "
    .. "has not been measured. " .. AGAIN .. ".",
  ["stirred-column"] = sliding("peclet.dem 1.1.0") .. "The effect on this page has not been measured. " .. AGAIN .. ".",
  ["pall-ring-packing"] = sliding("peclet.dem 1.1.0") .. "The rings may therefore come to rest in a looser or denser packing than they should; the effect on the "
    .. "porosity has not been measured. " .. AGAIN .. ".",
  ["dem-bulk-dosta2024"] = "This page explains the agreement in the drum by a rule for the friction that has since been found to be wrong: it "
    .. "gives too much friction. With the code of today the two mixing peaks of the drum come at 2.52 and 4.49 s without that rule and at 2.46 "
    .. "and 4.35 s with it. The silo and the impact have not been run again. The page will be computed again and its explanation rewritten.",
  ["sanity-checks"] = "Check 5 on this page is wrong. It reports a sideways speed of 2.97 for two spinning grains that collide and calls that "
    .. "right; the exact value is 1.44. Without gravity this version of peclet.dem gave too much friction. The repaired code gives 1.440. The "
    .. "other checks do not depend on this. The page will be computed again with the exact value.",
}

local WHEN = {
  ["tumbling-cubes"] = "January 2027", ["rotating-drum"] = "January 2027",
  ["stirred-column"] = "January 2027", ["pall-ring-packing"] = "January 2027",
  ["dem-bulk-dosta2024"] = "January 2027", ["sanity-checks"] = "January 2027",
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
    title = "To be recomputed (" .. (WHEN[page_slug()] or "December 2026") .. ")",
    content = pandoc.read(note, "markdown").blocks,
  })  -- returns two values: insert takes the first
  doc.blocks:insert(1, callout)
  return doc
end
