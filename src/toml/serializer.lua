--- TOML Serializer
-- Encodes Lua tables into TOML 1.0.0 format

local datetime_lib = require("toml.datetime")

local serializer = {}

--- Default options
local DEFAULT_OPTIONS = {
  indent = 2,
  sort_keys = false,
  inline_max_keys = 3,
  use_table_headers = false,
  array_huge_threshold = 5,
  use_array_table_format = true  -- Use [[array]] format for arrays of tables
}

--- Check if a table is an array (sequential integer keys)
-- @param tbl table Table to check
-- @return boolean True if array
local function is_array(tbl)
  if type(tbl) ~= "table" then
    return false
  end

  local count = 0
  for k, v in pairs(tbl) do
    if type(k) ~= "number" or k <= 0 or math.floor(k) ~= k then
      return false
    end
    count = count + 1
  end

  return count > 0
end

--- Escape a string for TOML basic string
-- @param str string String to escape
-- @return string Escaped string
local function escape_string(str)
  -- Escape special characters
  local escaped = str:gsub("\\", "\\\\")
                    :gsub('"', '\\"')
                    :gsub("\b", "\\b")
                    :gsub("\f", "\\f")
                    :gsub("\n", "\\n")
                    :gsub("\r", "\\r")
                    :gsub("\t", "\\t")

  return escaped
end

--- Serialize a value to TOML format
-- @param value any Value to serialize
-- @param table options Serializer options
-- @return string TOML representation
function serializer.serialize_value(value, options)
  local value_type = type(value)

  if value_type == "string" then
    -- Check if we can use literal string (no escape needed)
    if value:match("^[%w%s%-_%./]+$") and not value:match('[\']') then
      return '"' .. escape_string(value) .. '"'
    else
      return '"' .. escape_string(value) .. '"'
    end
  elseif value_type == "number" then
    -- Check if integer or float
    if math.floor(value) == value then
      return tostring(math.floor(value))
    else
      -- Handle special float values
      if value == math.huge then
        return "inf"
      elseif value == -math.huge then
        return "-inf"
      elseif value ~= value then
        return "nan"
      end
      return tostring(value)
    end
  elseif value_type == "boolean" then
    return tostring(value)
  elseif value_type == "table" then
    -- Check if it's a datetime table
    if value.type and (value.type == "datetime_offset" or
                       value.type == "datetime_local" or
                       value.type == "date_local" or
                       value.type == "time_local") then
      local serialized = datetime_lib.serialize(value)
      if serialized then
        return serialized
      else
        error("Failed to serialize datetime")
      end
    elseif is_array(value) then
      local elements = {}
      for _, v in ipairs(value) do
        table.insert(elements, serializer.serialize_value(v, options))
      end
      return "[" .. table.concat(elements, ", ") .. "]"
    else
      -- Inline table
      local kv_pairs = {}
      for k, v in pairs(value) do
        if type(k) == "string" then
          table.insert(kv_pairs, k .. " = " .. serializer.serialize_value(v, options))
        end
      end
      return "{" .. table.concat(kv_pairs, ", ") .. "}"
    end
  else
    error("Cannot serialize type: " .. value_type)
  end
end

--- Check if a table should be inline
-- @param tbl table Table to check
-- @param options table Serializer options
-- @return boolean True if should be inline
local function should_be_inline(tbl, options)
  local count = 0
  for k, v in pairs(tbl) do
    count = count + 1
    if count > options.inline_max_keys then
      return false
    end
  end

  -- Check if all values are simple (non-table)
  for k, v in pairs(tbl) do
    if type(v) == "table" and not is_array(v) then
      return false
    end
  end

  return true
end

--- Get sorted keys from a table
-- @param tbl table Table to get keys from
-- @return table Sorted keys
local function get_sorted_keys(tbl)
  local keys = {}
  for k, v in pairs(tbl) do
    if type(k) == "string" then
      table.insert(keys, k)
    end
  end
  table.sort(keys)
  return keys
end

--- Serialize a table to TOML format
-- @param data table Data to serialize
-- @param options table Serializer options
-- @param string prefix Key prefix for nested tables
-- @param number indent_level Current indentation level
-- @return string TOML representation
function serializer.encode(data, options, prefix, indent_level)
  options = options or {}
  for k, v in pairs(DEFAULT_OPTIONS) do
    if options[k] == nil then
      options[k] = v
    end
  end

  -- When using array table format, prefer dotted keys over inline tables
  if options.use_array_table_format then
    options.inline_max_keys = 1
  end

  prefix = prefix or ""
  indent_level = indent_level or 0

  local lines = {}
  local indent_str = string.rep(" ", indent_level * options.indent)

  if type(data) ~= "table" then
    return indent_str .. serializer.serialize_value(data, options)
  end

  -- Get keys to process
  local keys
  if options.sort_keys then
    keys = get_sorted_keys(data)
  else
    keys = {}
    for k, v in pairs(data) do
      if type(k) == "string" then
        table.insert(keys, k)
      end
    end
  end

  -- Separate simple values, arrays, and tables
  local simple_values = {}
  local arrays = {}
  local nested_tables = {}

  for _, key in ipairs(keys) do
    local value = data[key]
    local value_type = type(value)

    if value_type == "table" then
      if is_array(value) then
        arrays[key] = value
      else
        nested_tables[key] = value
      end
    else
      simple_values[key] = value
    end
  end

  -- Serialize simple values first (to maintain order like original file)
  for key, value in pairs(simple_values) do
    local full_key = prefix ~= "" and prefix .. "." .. key or key
    local serialized = serializer.serialize_value(value, options)
    table.insert(lines, indent_str .. full_key .. " = " .. serialized)
  end

  -- Serialize nested tables (before arrays when use_array_table_format is true)
  for key, value in pairs(nested_tables) do
    local full_key = prefix ~= "" and prefix .. "." .. key or key

    -- Check if it's a datetime table - serialize inline as single value
    if value.type and (value.type == "datetime_offset" or
                       value.type == "datetime_local" or
                       value.type == "date_local" or
                       value.type == "time_local") then
      local serialized = datetime_lib.serialize(value)
      if serialized then
        table.insert(lines, indent_str .. full_key .. " = " .. serialized)
      else
        error("Failed to serialize datetime: " .. full_key)
      end
    elseif options.use_table_headers then
      -- Use table header syntax
      table.insert(lines, "")
      table.insert(lines, indent_str .. "[" .. full_key .. "]")

      -- Get nested table content
      local nested_lines = {}
      local nested_keys = options.sort_keys and get_sorted_keys(value) or {}
      if #nested_keys == 0 then
        for k, v in pairs(value) do
          if type(k) == "string" then
            table.insert(nested_keys, k)
          end
        end
      end

      for _, nested_key in ipairs(nested_keys) do
        local nested_value = value[nested_key]
        if type(nested_value) ~= "table" or (type(nested_value) == "table" and should_be_inline(nested_value, options)) then
          local serialized = serializer.serialize_value(nested_value, options)
          table.insert(nested_lines, indent_str .. string.rep(" ", options.indent) .. nested_key .. " = " .. serialized)
        end
      end

      for _, line in ipairs(nested_lines) do
        table.insert(lines, line)
      end
    elseif should_be_inline(value, options) then
      -- Inline table
      local full_key = prefix ~= "" and prefix .. "." .. key or key
      local serialized = serializer.serialize_value(value, options)
      table.insert(lines, indent_str .. full_key .. " = " .. serialized)
    else
      -- Recursive nested table (dotted keys)
      local nested_result = serializer.encode(value, options, full_key, indent_level)
      for line in nested_result:gmatch("[^\r\n]+") do
        if line ~= "" then
          table.insert(lines, line)
        end
      end
    end
  end

  -- Serialize arrays last
  for key, value in pairs(arrays) do
    local full_key = prefix ~= "" and prefix .. "." .. key or key

    -- Check if this is an array of tables and we should use array table format
    local use_array_table = options.use_array_table_format and
                           #value > 0 and
                           type(value[1]) == "table"

    if use_array_table then
      -- Use [[arrayname]] format for each element
      for idx, element in ipairs(value) do
        -- Add blank line before first element only if there's already content
        if idx == 1 and #lines > 0 then
          table.insert(lines, "")
        end

        table.insert(lines, indent_str .. "[[" .. full_key .. "]]")

        -- Serialize each field in the element
        if type(element) == "table" then
          local elem_keys = options.sort_keys and get_sorted_keys(element) or {}
          if #elem_keys == 0 then
            for k in pairs(element) do
              table.insert(elem_keys, k)
            end
          end

          for _, elem_key in ipairs(elem_keys) do
            if type(element[elem_key]) ~= "table" then
              local serialized = serializer.serialize_value(element[elem_key], options)
              table.insert(lines, indent_str .. string.rep(" ", options.indent) .. elem_key .. " = " .. serialized)
            end
          end
        else
          -- Primitive value in array
          local serialized = serializer.serialize_value(element, options)
          table.insert(lines, indent_str .. string.rep(" ", options.indent) .. full_key .. " = " .. serialized)
        end
      end

      -- Add blank line after array table section to separate from other content
      table.insert(lines, "")
    else
      -- Use inline array format
      local serialized = serializer.serialize_value(value, options)
      table.insert(lines, indent_str .. full_key .. " = " .. serialized)
    end
  end

  local result = table.concat(lines, "\n")
  -- Ensure file ends with newline
  if result ~= "" then
    result = result .. "\n"
  end
  return result
end

--- Encode Lua table to TOML string (convenience wrapper)
-- @param data table Lua data
-- @param table options Serializer options
-- @return string TOML string
function serializer.encode_to_string(data, options)
  return serializer.encode(data, options)
end

return serializer
