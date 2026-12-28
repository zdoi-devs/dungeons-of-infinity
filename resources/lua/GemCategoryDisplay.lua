-- Code for Z3DoI:Gems on ALttPR Wiki

local p = {}

local excludedElements = {
  sword = true,
  mail = true,
  gloves = true,
  shield = true,
  boomerang = true,
  blue = true,
  red = true
}

-- Find the alias key whose array contains the given item.
local function getAliasName(aliases, item)
  for aliasName, values in pairs(aliases or {}) do
    for _, value in ipairs(values) do
      if value == item then
        return aliasName
      end
    end
  end

  return nil
end

local function ucfirst(input)
  return input:gsub("^%l", string.upper)
end

-- Use dashed aliases to learn equivalent element names, such as
-- "hearts" -> "health" and "wealth" -> "rupees".
local function getElementAliases(aliases)
  local elementAliases = {}

  for aliasName, values in pairs(aliases or {}) do
    local aliasCategory, aliasElement =
        aliasName:match('^([^-]+)-(.+)$')

    if aliasCategory then
      for _, value in ipairs(values) do
        local valueCategory, valueElement =
            value:match('^([^-]+)-(.+)$')

        if valueCategory == aliasCategory and valueElement then
          elementAliases[aliasElement] = valueElement
          elementAliases[valueElement] = valueElement
        end
      end
    end
  end

  return elementAliases
end

-- Add a recipe to a group's item list, without duplicates.
local function addRecipe(group, itemName, recipe)
  group[itemName] = group[itemName] or {}

  for _, existingRecipe in ipairs(group[itemName]) do
    if existingRecipe == recipe then
      return
    end
  end

  table.insert(group[itemName], recipe)
end

-- Render one item, using its alias and optional pagenames mapping.
local function renderItem(frame, json, originalItem, showName)
  if showName == nil then showName = false end

  originalItem = tostring(originalItem)

  local aliasName = getAliasName(json.aliases, originalItem)
  local displayItem = aliasName or originalItem

  -- Try the alias's pagenames entry first, then the original item's.
  local pageName = json.pagenames
      and (json.pagenames[displayItem] or json.pagenames[originalItem])

  if not pageName then
    local parts = mw.text.split(displayItem, "-", true)
    if parts[1] == "pendant" or parts[1] == "rod" then
      pageName = ucfirst(parts[1]) .. " of " .. ucfirst(parts[2])
    else
      pageName = ""
      for k,v in pairs(parts) do
        pageName = pageName .. ucfirst(v) .. " "
      end
    end
  end

  if pageName then
    local itemTitle = frame:preprocess(
      '{{Icon|' .. tostring(pageName) .. '}}'
    )
    if showName then
      local prefix = "Z3DoI-"
      if pageName:sub(1,#prefix) == prefix then
        pageName = pageName:sub(#prefix+1)
      end
      itemTitle = frame:preprocess('{{Z3DoI|' .. pageName .. '}}') .. '<br />' .. itemTitle
    end
    return itemTitle
  end

  return mw.text.nowiki(displayItem)
end

-- Render tables for groups that contain at least two distinct items.
local function buildTables(groups, title, frame, json)
  local output = {}
  local groupNames = {}

  table.insert(output, '=' .. title .. '=')

  for groupName, items in pairs(groups) do
    local itemCount = 0
    for _ in pairs(items) do
      itemCount = itemCount + 1
    end

    if itemCount > 1 then
      table.insert(groupNames, groupName)
    end
  end

  table.sort(groupNames)

  for _, groupName in ipairs(groupNames) do
    local items = groups[groupName]
    local itemNames = {}

    for itemName in pairs(items) do
      table.insert(itemNames, itemName)
    end
    table.sort(itemNames)

    table.insert(output, '== ' .. ucfirst(groupName) .. ' ==')
    table.insert(output, '{| class="wikitable"')
    table.insert(output, '! Item')

    for _, itemName in ipairs(itemNames) do
      table.insert(output, '! ' .. renderItem(frame, json, itemName, true))
    end

    table.insert(output, '|-')
    table.insert(output, '! Gems')

    for _, itemName in ipairs(itemNames) do
      local combos = items[itemName]
      local comboList = ""
      for _, combo in ipairs(combos) do
        local comboItems = mw.text.split(combo, "+", true)
        for _, comboItem in ipairs(comboItems) do
          comboList = comboList .. frame:preprocess('{{Z3DoI|' .. ucfirst(comboItem) .. '}}') .. " "
        end
        comboList = comboList .. "<br />"
        for _, comboItem in ipairs(comboItems) do
          comboList = comboList .. frame:preprocess('{{Icon|' .. comboItem .. '}}')
        end
      end
      table.insert(
        output,
        '! ' .. comboList
      )
    end

    table.insert(output, '|}')
  end

  return table.concat(output, '\n')
end

function p.show(frame)
  local json = mw.loadJsonData('Module:Z3DoI:GemData.json')
  local categories = {}
  local elements = {}
  local elementAliases = getElementAliases(json.aliases)

  for _, outerKey in ipairs(json.order) do
    local group = json.data[outerKey]

    for _, innerKey in ipairs(json.order) do
      local entry = group and group[innerKey]

      if entry then
        local items = {}

        if type(entry.item) == 'table' then
          items = entry.item
        elseif entry.item ~= nil then
          items = { entry.item }
        end

        for _, rawItem in ipairs(items) do
          local originalItem = tostring(rawItem)
          local aliasName =
              getAliasName(json.aliases, originalItem)
          local itemName = aliasName or originalItem
          local category, element =
              itemName:match('^([^-]+)-(.+)$')

          -- Special cases: these items belong to the lamp category.
          if itemName == 'oil-lamp' or originalItem == 'lamp' then
            category = 'lamp'
            itemName = 'oil-lamp'
          elseif originalItem == 'candle' then
            category = 'lamp'
            itemName = 'candle'
          end

          if category then
            -- Don't create an "oil" category.
            if category == 'oil' then
              category = 'lamp'
            end

            local recipe = outerKey .. '+' .. innerKey
            categories[category] = categories[category] or {}
            addRecipe(categories[category], itemName, recipe)

            if element then
              element = elementAliases[element] or element

              if not excludedElements[element:lower()] then
                elements[element] = elements[element] or {}
                addRecipe(elements[element], itemName, recipe)
              end
            end
          end
        end
      end
    end
  end

  return buildTables(categories, 'Category', frame, json)
      .. '\n'
      .. buildTables(elements, 'Element', frame, json)
end

return p
