local identifiers = {}

function CodeBlock(block)
  if not block.classes:includes("plantuml") then
    return nil
  end

  local identifier = block.identifier
  local alt = block.attributes.alt
  -- Quarto's global error function logs without stopping the render.
  assert(identifier:match("^[%w_-]+$") and not identifiers[identifier],
    "PlantUML diagrams require a unique, filename-safe identifier")
  assert(alt and alt ~= "", "PlantUML diagram " .. identifier .. " requires alt text")
  identifiers[identifier] = true

  local image = pandoc.pipe(
    "plantuml",
    {"-tpng", "-pipe", "-noerror", "-charset", "UTF8"},
    block.text
  )
  -- Verify that the output is a valid PNG image.
  -- The first 8 bytes of a PNG file are the standard PNG signature.
  assert(image:sub(1, 8) == "\137PNG\r\n\26\n",
    "PlantUML failed to render diagram " .. identifier)

  local filename = identifier .. ".png"
  pandoc.mediabag.insert(filename, "image/png", image)
  return pandoc.Para({pandoc.Image(alt, filename)})
end
