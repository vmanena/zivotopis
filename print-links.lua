-- Add short project addresses to PDF and DOCX without duplicating Markdown data.
local function add_project_addresses(doc)
  local in_projects = false
  for _, block in ipairs(doc.blocks) do
    if block.t == "Header" and block.level <= 2 then
      in_projects = block.level == 2 and
        pandoc.utils.stringify(block.content) == "Vybrané současné projekty"
    elseif in_projects and (block.t == "Para" or block.t == "Plain") then
      local first = block.content[1]
      local link = first and first.t == "Strong" and first.content[1]
      if link and link.t == "Link" and link.target:match("^https?://") then
        local address = link.target:gsub("^https?://", ""):gsub("/+$", "")
        local name = pandoc.utils.stringify(link.content)
        if name:lower() ~= address:lower() then
          block.content:insert(2, pandoc.Space())
          block.content:insert(3, pandoc.Str("(" .. address .. ")"))
        end
      end
    end
  end
  return doc
end

-- Keep only contact links clickable in printable and editable formats.
local function keep_contact_links(link)
  local target = link.target
  if target:match("^mailto:") or target:match("^tel:") or
     target == "https://manena.info" or target == "https://manena.info/" then
    return link
  end
  return link.content
end

return {
  { Pandoc = add_project_addresses },
  { Link = keep_contact_links }
}
