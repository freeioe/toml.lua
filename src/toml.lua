--- TOML 1.0.0 Parser and Serializer for Lua 5.4
-- Pure Lua implementation of TOML 1.0.0 specification

local Lexer = require("toml.lexer")
local Parser = require("toml.parser")
local toml_error = require("toml.error")

local toml = {}

--- Parse TOML string into Lua table
-- @param input string TOML document
-- @return table|nil parsed_data Parsed TOML as nested Lua tables
-- @return string|nil error_msg Error message if parsing failed
function toml.parse(input)
  if type(input) ~= "string" then
    return nil, "Input must be a string"
  end

  local ok, result = pcall(function()
    local lexer = Lexer.new(input)
    local parser = Parser.new(lexer)
    local ast_doc = parser:parse()
    return toml.ast_to_table(ast_doc)
  end)

  if not ok then
    local err_msg = toml_error.to_string(result)
    return nil, err_msg
  end

  return result
end

--- Parse TOML file
-- @param path string File path
-- @return table|nil parsed_data Parsed TOML as nested Lua tables
-- @return string|nil error_msg Error message if parsing failed
function toml.parse_file(path)
  local file, err = io.open(path, "r")
  if not file then
    return nil, "Cannot open file: " .. err
  end

  local content = file:read("*all")
  file:close()

  return toml.parse(content)
end

--- Convert AST node to Lua table
-- @param node table AST node
-- @return table Lua table representation
function toml.ast_to_table(node)
  if not node then
    return {}
  end

  local node_type = node.type

  if node_type == "Document" then
    local result = toml.ast_to_table(node.root)
    -- Merge all tables into result
    for key, tbl_node in pairs(node.tables) do
      if tbl_node.is_array then
        result[key] = {}
        for _, item in ipairs(tbl_node.array_items) do
          table.insert(result[key], toml.ast_to_table(item))
        end
      else
        result[key] = toml.ast_to_table(tbl_node)
      end
    end
    return result
  end

  if node_type == "Table" then
    local result = {}
    for key, value_node in pairs(node.values) do
      result[key] = toml.ast_to_table(value_node)
    end
    return result
  end

  if node_type == "InlineTable" then
    local result = {}
    for key, value_node in pairs(node.values) do
      result[key] = toml.ast_to_table(value_node)
    end
    return result
  end

  if node_type == "Array" then
    local result = {}
    for _, value_node in ipairs(node.values) do
      table.insert(result, toml.ast_to_table(value_node))
    end
    return result
  end

  if node_type == "String" then
    return node.value
  end

  if node_type == "Integer" then
    return node.value
  end

  if node_type == "Float" then
    return node.value
  end

  if node_type == "Boolean" then
    return node.value
  end

  if node_type == "DateTime" then
    return node.value
  end

  -- Unknown node type
  return nil
end

--- Encode Lua table to TOML string
-- @param data table Lua data
-- @param table options Serializer options
-- @return string toml_string
function toml.encode(data, options)
  error("TOML encoding not yet implemented")
end

--- Encode Lua table to TOML file
-- @param data table Lua data
-- @param path string Output path
-- @param table options Serializer options
-- @return boolean success
-- @return string|nil error_msg
function toml.encode_file(data, path, options)
  error("TOML encoding not yet implemented")
end

--- Validate parsed data structure
-- @param data table Parsed TOML data
-- @return boolean valid
-- @return string|nil error_msg
function toml.validate(data)
  -- Basic validation: check if it's a table
  if type(data) ~= "table" then
    return false, "Data must be a table"
  end

  return true
end

return toml
