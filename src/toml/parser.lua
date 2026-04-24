--- TOML Parser
-- Recursive descent parser for TOML 1.0.0

local toml_error = require("toml.error")
local ast = require("toml.ast")
local datetime_lib = require("toml.datetime")

local Parser = {}
Parser.__index = Parser

--- Create a new parser
-- @param lexer Lexer The lexer to use
-- @return table Parser object
function Parser.new(lexer)
  return setmetatable({
    lexer = lexer,
    current_token = nil,
    cached_token = nil  -- Cached peek token
  }, Parser)
end

--- Get the next token from the lexer
-- @return table Next token
function Parser:next_token()
  if self.cached_token then
    local token = self.cached_token
    self.cached_token = nil
    self.current_token = token
    return token
  end

  local token = self.lexer:next_token()
  self.current_token = token
  return token
end

--- Peek at the next token without consuming it
-- @return table Next token
function Parser:peek_token()
  if not self.cached_token then
    self.cached_token = self.lexer:next_token()
  end
  return self.cached_token
end

--- Expect a specific token type
-- @param token_type string Expected token type
-- @return table Token if type matches
-- @raise error if type doesn't match
function Parser:expect(token_type)
  local token = self:next_token()

  if token.type ~= token_type then
    self:error(string.format("Expected %s, got %s", token_type, token.type))
  end

  return token
end

--- Raise a parse error
-- @param msg string Error message
-- @raise error always
function Parser:error(msg)
  local token = self.current_token or {line = 1, column = 1}
  local err = toml_error.ParseError.new(msg, token.line, token.column)
  error(err)
end

--- Skip newlines and comments
function Parser:skip_newlines_and_comments()
  while true do
    local tok = self:peek_token()
    if tok.type == "newline" or tok.type == "comment" then
      self:next_token()
    else
      break
    end
  end
end

--- Parse a TOML document
-- @return table AST document node
function Parser:parse()
  local doc = ast.document()
  self:skip_newlines_and_comments()

  while self:peek_token().type ~= "eof" do
    self:parse_statement(doc)
    self:skip_newlines_and_comments()
  end

  return doc
end

--- Parse a statement (table header or key-value pair)
-- @param doc table Document node to modify
function Parser:parse_statement(doc)
  local tok = self:peek_token()

  if tok.type == "bracket_left" then
    self:parse_table_header(doc)
  elseif tok.type == "bracket_double_left" then
    self:parse_array_table_header(doc)
  elseif tok.type == "identifier" or tok.type == "string_basic" or tok.type == "string_literal" then
    self:parse_key_value(doc.root.values)
  else
    self:error("Expected table header or key-value pair")
  end
end

--- Parse a key (identifier or string)
-- @return table Key (array of strings for dotted keys)
function Parser:parse_key()
  local key_parts = {}

  while true do
    local token = self:next_token()

    if token.type == "identifier" then
      table.insert(key_parts, token.value)
    elseif token.type == "string_basic" or token.type == "string_literal" then
      table.insert(key_parts, token.value)
    else
      self:error("Expected key")
    end

    -- Check for dotted key
    local next_token = self:peek_token()
    if next_token.type == "dot" then
      self:next_token() -- Consume dot
    else
      break
    end
  end

  return key_parts
end

--- Parse a key-value pair
-- @param current_table table Current table to add key-value to
function Parser:parse_key_value(current_table)
  local key = self:parse_key()
  self:expect("equal")

  local value = self:parse_value()

  -- Handle dotted keys (create nested tables)
  if #key > 1 then
    local current = current_table
    for i = 1, #key - 1 do
      if not current[key[i]] then
        current[key[i]] = ast.inline_table({})
      end
      current = current[key[i]].values
    end
    current[key[#key]] = value
  else
    current_table[key[1]] = value
  end
end

--- Parse a value
-- @return table AST value node
function Parser:parse_value()
  local tok = self:peek_token()

  if tok.type == "string_basic" or tok.type == "string_literal" or
     tok.type == "string_ml_basic" or tok.type == "string_ml_literal" then
    return self:parse_string()
  elseif tok.type == "integer" then
    return self:parse_integer()
  elseif tok.type == "float" then
    return self:parse_float()
  elseif tok.type == "boolean" then
    return self:parse_boolean()
  elseif tok.type == "datetime" then
    return self:parse_datetime()
  elseif tok.type == "brace_left" then
    return self:parse_inline_table()
  elseif tok.type == "bracket_left" then
    return self:parse_array()
  else
    self:error("Expected value")
  end
end

--- Parse a string value
-- @return table AST string node
function Parser:parse_string()
  local token = self:next_token()

  local quote_type = "basic"
  if token.type == "string_literal" then
    quote_type = "literal"
  elseif token.type == "string_ml_basic" then
    quote_type = "ml_basic"
  elseif token.type == "string_ml_literal" then
    quote_type = "ml_literal"
  end

  return ast.string(token.value, quote_type)
end

--- Parse an integer value
-- @return table AST integer node
function Parser:parse_integer()
  local token = self:expect("integer")
  return ast.integer(token.value, "10")
end

--- Parse a float value
-- @return table AST float node
function Parser:parse_float()
  local token = self:expect("float")
  return ast.float(token.value)
end

--- Parse a boolean value
-- @return table AST boolean node
function Parser:parse_boolean()
  local token = self:expect("boolean")
  return ast.boolean(token.value)
end

--- Parse a datetime value
-- @return table AST datetime node
function Parser:parse_datetime()
  local token = self:expect("datetime")
  local dt = datetime_lib.parse(token.value)

  if not dt then
    self:error("Invalid datetime format: " .. token.value)
  end

  return ast.datetime(dt, dt.type)
end

--- Parse an inline table
-- @return table AST inline table node
function Parser:parse_inline_table()
  self:expect("brace_left")
  self:skip_newlines_and_comments()

  local values = {}

  while self:peek_token().type ~= "brace_right" do
    local key = self:parse_key()
    self:expect("equal")
    local value = self:parse_value()
    values[key[1]] = value

    self:skip_newlines_and_comments()

    local next_token = self:peek_token()
    if next_token.type == "comma" then
      self:next_token()
      self:skip_newlines_and_comments()
    end
  end

  self:expect("brace_right")

  return ast.inline_table(values)
end

--- Parse an array
-- @return table AST array node
function Parser:parse_array()
  self:expect("bracket_left")
  self:skip_newlines_and_comments()

  local values = {}

  while self:peek_token().type ~= "bracket_right" do
    local value = self:parse_value()
    table.insert(values, value)

    self:skip_newlines_and_comments()

    local next_token = self:peek_token()
    if next_token.type == "comma" then
      self:next_token()
      self:skip_newlines_and_comments()
    end
  end

  self:expect("bracket_right")

  return ast.array(values)
end

--- Parse a table header [section]
-- @param doc table Document node to modify
function Parser:parse_table_header(doc)
  self:expect("bracket_left")
  local key_parts = self:parse_key()
  self:expect("bracket_right")

  local key = table.concat(key_parts, ".")

  local table_node = ast.table(key)
  doc.tables[key] = table_node

  -- Parse key-value pairs for this table
  self:skip_newlines_and_comments()

  while self:peek_token().type ~= "eof" and
        self:peek_token().type ~= "bracket_left" and
        self:peek_token().type ~= "bracket_double_left" do
    self:parse_key_value(table_node.values)
    self:skip_newlines_and_comments()
  end
end

--- Parse an array of tables header [[section]]
-- @param doc table Document node to modify
function Parser:parse_array_table_header(doc)
  self:expect("bracket_double_left")
  local key_parts = self:parse_key()
  self:expect("bracket_double_right")

  local key = table.concat(key_parts, ".")

  -- Create array table if it doesn't exist
  if not doc.tables[key] then
    doc.tables[key] = ast.table(key)
    doc.tables[key].is_array = true
    doc.tables[key].array_items = {}
  end

  local table_node = ast.table(key)
  table_node.is_array = true
  table.insert(doc.tables[key].array_items, table_node)

  -- Parse key-value pairs for this array item
  self:skip_newlines_and_comments()

  while self:peek_token().type ~= "eof" and
        self:peek_token().type ~= "bracket_left" and
        self:peek_token().type ~= "bracket_double_left" do
    self:parse_key_value(table_node.values)
    self:skip_newlines_and_comments()
  end
end

return Parser
