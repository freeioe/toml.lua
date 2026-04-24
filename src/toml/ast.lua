--- TOML AST (Abstract Syntax Tree) Node Definitions
-- Defines the structure of parsed TOML documents

local ast = {}

--- AST node types
ast.NodeType = {
  DOCUMENT = "Document",
  TABLE = "Table",
  KEY_VALUE = "KeyValue",
  ARRAY = "Array",
  INLINE_TABLE = "InlineTable",
  STRING = "String",
  INTEGER = "Integer",
  FLOAT = "Float",
  BOOLEAN = "Boolean",
  DATETIME = "DateTime",
}

--- Create a document node
-- @return table Document node
function ast.document()
  return {
    type = ast.NodeType.DOCUMENT,
    tables = {},  -- Map of table key path to table node
    root = ast.table()
  }
end

--- Create a table node
-- @param string|table key The table key (string or array of strings for dotted keys)
-- @return table Table node
function ast.table(key)
  return {
    type = ast.NodeType.TABLE,
    key = key or "",
    values = {},  -- Map of key to value node
    is_array = false  -- True if this is an array of tables element
  }
end

--- Create a key-value node
-- @param table key The key (array of strings for dotted keys)
-- @param table value The value node
-- @return table Key-value node
function ast.key_value(key, value)
  return {
    type = ast.NodeType.KEY_VALUE,
    key = key,
    value = value
  }
end

--- Create an array node
-- @param table values Array of value nodes
-- @return table Array node
function ast.array(values)
  return {
    type = ast.NodeType.ARRAY,
    values = values or {}
  }
end

--- Create an inline table node
-- @param table values Map of key to value nodes
-- @return table Inline table node
function ast.inline_table(values)
  return {
    type = ast.NodeType.INLINE_TABLE,
    values = values or {}
  }
end

--- Create a string node
-- @param string value The string value
-- @param string quote_type The quote type ("basic", "literal", "ml_basic", "ml_literal")
-- @return table String node
function ast.string(value, quote_type)
  return {
    type = ast.NodeType.STRING,
    value = value,
    quote_type = quote_type or "basic"
  }
end

--- Create an integer node
-- @param number value The integer value
-- @param string base The number base ("10", "16", "8", "2")
-- @return table Integer node
function ast.integer(value, base)
  return {
    type = ast.NodeType.INTEGER,
    value = value,
    base = base or "10"
  }
end

--- Create a float node
-- @param number value The float value
-- @return table Float node
function ast.float(value)
  return {
    type = ast.NodeType.FLOAT,
    value = value
  }
end

--- Create a boolean node
-- @param boolean value The boolean value
-- @return table Boolean node
function ast.boolean(value)
  return {
    type = ast.NodeType.BOOLEAN,
    value = value
  }
end

--- Create a datetime node
-- @param table value Datetime components
-- @param string datetime_type Type of datetime ("offset", "local", "date", "time")
-- @return table DateTime node
function ast.datetime(value, datetime_type)
  return {
    type = ast.NodeType.DATETIME,
    value = value,
    datetime_type = datetime_type or "offset"
  }
end

return ast
