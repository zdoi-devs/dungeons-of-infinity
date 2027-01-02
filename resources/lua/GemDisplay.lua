-- Code for Z3DoI:Gems on ALttPR Wiki

local p = {}

-- Find the alias key whose array contains the given item.
local function getAliasName(aliases, item)
  if not aliases then
    return nil
  end

  for aliasName, values in pairs(aliases) do
    for _, value in ipairs(values) do
      if value == item then
        return aliasName
      end
    end
  end

  return nil
end

-- Make a capitalized, linked gem heading followed by its icon.
local function renderGemHeading(frame, gem)
  local label = gem:sub(1, 1):upper() .. gem:sub(2)
  local gemLink = frame:preprocess('{{Z3DoI|' .. label .. '}}')
  local icon = frame:preprocess('{{Icon|' .. gem .. '}}')

  return gemLink .. '<br />' .. icon
end

-- Render one item, using its alias and optional pagenames mapping.
local function renderItem(frame, json, originalItem)
  originalItem = tostring(originalItem)

  local aliasName = getAliasName(json.aliases, originalItem)
  local displayItem = aliasName or originalItem

  -- Try the alias's pagenames entry first, then the original item's.
  local pageName = json.pagenames
      and (json.pagenames[displayItem] or json.pagenames[originalItem])

  if pageName then
    return frame:preprocess(
      '{{Icon|' .. tostring(pageName) .. '}}'
    )
  end

  return mw.text.nowiki(displayItem)
end

function p.show(frame)
  local json = mw.loadJsonData('Module:Z3DoI:GemData.json')
  local rows = { '{| class="wikitable"' }

  -- Use the order list for column headings.
  local headers = { '! Gem' }
  for _, outerKey in ipairs(json.order) do
    table.insert(headers, '!! ' .. renderGemHeading(frame, outerKey))
  end
  table.insert(rows, table.concat(headers, ' '))

  -- Use the order list for row headings.
  for _, innerKey in ipairs(json.order) do
    table.insert(rows, '|-')
    local cells = { '! ' .. renderGemHeading(frame, innerKey) }

    -- Look up this row's entry in each column.
    for _, outerKey in ipairs(json.order) do
      local group = json.data[outerKey]
      local entry = group and group[innerKey]
      local cell = ''

      if entry then
        local items = {}

        if type(entry.item) == 'table' then
          -- Render array items in order, without a separator.
          for _, item in ipairs(entry.item) do
            table.insert(items, renderItem(frame, json, item))
          end
        elseif entry.item ~= nil then
          -- Also support a single item string.
          table.insert(items, renderItem(frame, json, entry.item))
        end

        cell = table.concat(items, '')

        -- Append the quantity when present.
        if entry.q ~= nil then
          if cell ~= '' then
            cell = cell .. ' × '
          end
          cell = cell .. mw.text.nowiki(tostring(entry.q))
        end
      end

      -- Keep empty cells so the columns stay aligned.
      table.insert(cells, '|| ' .. cell)
    end

    table.insert(rows, table.concat(cells, ' '))
  end

  table.insert(rows, '|}')
  return table.concat(rows, '\n')
end

return p
