--- TOML Lexer (Tokenizer)
-- Converts TOML input text into a stream of tokens

local error = require("toml.error")

local Lexer = {}
Lexer.__index = Lexer

--- Create a new lexer
-- @param input string TOML input text
-- @return table Lexer object
function Lexer.new(input)
  return setmetatable({
    input = input or "",
    pos = 1,
    line = 1,
    column = 1,
    peeked_token = nil
  }, Lexer)
end

--- Get current character
-- @return string|nil Current character or nil
function Lexer:current()
  return self.input:sub(self.pos, self.pos)
end

--- Peek ahead at next character
-- @param number offset Number of characters to peek ahead (default 1)
-- @return string|nil Character at offset or nil
function Lexer:peek(offset)
  offset = offset or 1
  return self.input:sub(self.pos + offset, self.pos + offset)
end

--- Advance to next character
-- @return string Character that was advanced past
function Lexer:advance()
  local ch = self:current()
  self.pos = self.pos + 1

  if ch == "\n" then
    self.line = self.line + 1
    self.column = 1
  else
    self.column = self.column + 1
  end

  return ch
end

--- Skip whitespace (space and tab only, not newlines)
function Lexer:skip_whitespace()
  while self:current() == " " or self:current() == "\t" do
    self:advance()
  end
end

--- Check if at end of input
-- @return boolean True if at EOF
function Lexer:is_eof()
  return self.pos > #self.input
end

--- Create a token
-- @param token_type string Token type
-- @param value any Token value
-- @return table Token object
function Lexer:token(token_type, value)
  return {
    type = token_type,
    value = value,
    line = self.token_line or self.line,
    column = self.token_column or self.column
  }
end

--- Lex an identifier (bare key)
-- @return table|nil Token or nil if not an identifier
function Lexer:lex_identifier()
  local start_pos = self.pos
  local start_col = self.column
  local start_line = self.line

  -- Bare keys: ASCII letters, digits, underscore, dash
  local ch = self:current()
  if not (ch:match("[A-Za-z_]") or (ch:match("[0-9]") and self.pos > start_pos)) then
    return nil
  end

  local value = ""
  while self:current() do
    ch = self:current()
    if ch:match("[A-Za-z0-9_-]") then
      value = value .. ch
      self:advance()
    else
      break
    end
  end

  if #value == 0 then
    return nil
  end

  -- Check for reserved keywords (boolean)
  if value == "true" or value == "false" then
    return self:token("boolean", value == "true")
  end

  -- Check for special float values
  if value == "inf" or value == "nan" then
    return self:token("float", self:parse_special_float(value))
  end

  return self:token("identifier", value)
end

--- Parse special float values (inf, nan)
-- @param value string The string value
-- @return number Float value
function Lexer:parse_special_float(value)
  if value == "inf" then
    return math.huge
  elseif value == "nan" then
    return 0 / 0 -- NaN
  end
  return 0 / 0
end

--- Lex a number (integer or float)
-- @return table|nil Token or nil if not a number
function Lexer:lex_number()
  local start_pos = self.pos
  local start_line = self.line
  local start_col = self.column

  local ch = self:current()

  -- Check for sign
  local has_sign = false
  if ch == "+" or ch == "-" then
    has_sign = true
    self:advance()
    ch = self:current()
  end

  -- Check for special float values
  if ch == "i" or ch == "n" then
    local value = ""
    while self:current() and self:current():match("[a-z]") do
      value = value .. self:current()
      self:advance()
    end

    if value == "inf" or value == "nan" then
      local num_value = self:parse_special_float(value)
      if has_sign and value == "inf" then
        -- Handle +inf and -inf
        local sign = self.input:sub(start_pos, start_pos)
        if sign == "-" then
          num_value = -math.huge
        else
          num_value = math.huge
        end
      end
      return self:token("float", num_value)
    end

    -- Not a special value, rewind
    self.pos = start_pos
    self.column = start_col
    return nil
  end

  -- Check for base prefixes
  local base = 10
  if ch == "0" then
    local next_ch = self:peek()
    if next_ch == "x" or next_ch == "X" then
      base = 16
      self:advance()
      self:advance()
    elseif next_ch == "o" or next_ch == "O" then
      base = 8
      self:advance()
      self:advance()
    elseif next_ch == "b" or next_ch == "B" then
      base = 2
      self:advance()
      self:advance()
    end
  end

  -- Collect digits and underscores
  local value = ""
  local has_digit = false
  local has_underscore = false

  while self:current() do
    ch = self:current()
    if base == 10 and ch:match("[0-9]") then
      value = value .. ch
      has_digit = true
      self:advance()
    elseif base == 16 and ch:match("[0-9a-fA-F]") then
      value = value .. ch
      has_digit = true
      self:advance()
    elseif base == 8 and ch:match("[0-7]") then
      value = value .. ch
      has_digit = true
      self:advance()
    elseif base == 2 and ch:match("[01]") then
      value = value .. ch
      has_digit = true
      self:advance()
    elseif ch == "_" then
      has_underscore = true
      self:advance()
    else
      break
    end
  end

  if not has_digit then
    self.pos = start_pos
    self.column = start_col
    return nil
  end

  -- Remove underscores for conversion
  local clean_value = value:gsub("_", "")

  -- Check if it's a float
  local next_ch = self:current()
  if next_ch == "." then
    -- Float with fractional part
    local peek2 = self:peek(2)
    if peek2 and peek2:match("[0-9]") then
      local is_negative = has_sign and self.input:sub(start_pos, start_pos) == "-"
      return self:lex_float_fractional(clean_value, start_pos, start_col, is_negative)
    end
  end

  if next_ch == "e" or next_ch == "E" then
    -- Float with exponent part
    local is_negative = has_sign and self.input:sub(start_pos, start_pos) == "-"
    return self:lex_float_exponent(clean_value, start_pos, start_col, is_negative)
  end

  -- It's an integer
  local num_value = tonumber(clean_value, base)
  if has_sign then
    local sign = self.input:sub(start_pos, start_pos)
    if sign == "-" then
      num_value = -num_value
    end
  end

  return self:token("integer", num_value)
end

--- Lex a float with fractional part
-- @param int_part string Integer part as string
-- @param start_pos number Starting position (for error recovery)
-- @param start_col number Starting column (for error recovery)
-- @param is_negative boolean Whether the number is negative
-- @return table Float token
function Lexer:lex_float_fractional(int_part, start_pos, start_col, is_negative)
  self:advance() -- Skip the decimal point

  local frac_part = ""
  while self:current() and self:current():match("[0-9]") do
    frac_part = frac_part .. self:current()
    self:advance()
  end

  local value_str = int_part .. "." .. frac_part
  local value = tonumber(value_str)
  if not value then
    self.pos = start_pos
    return nil
  end

  -- Apply negative sign
  if is_negative then
    value = -value
  end

  -- Check for exponent
  if self:current() == "e" or self:current() == "E" then
    local exp_token = self:lex_float_exponent(tostring(value), start_pos, start_col)
    if exp_token then
      return exp_token
    end
  end

  return self:token("float", value)
end

--- Lex a float with exponent part
-- @param base_str string Base number as string
-- @param start_pos number Starting position (for error recovery)
-- @param start_col number Starting column (for error recovery)
-- @param is_negative boolean Whether the base number is negative
-- @return table Float token
function Lexer:lex_float_exponent(base_str, start_pos, start_col, is_negative)
  self:advance() -- Skip 'e' or 'E'

  local exp_str = ""

  -- Optional sign in exponent (this is separate from the base sign)
  if self:current() == "+" or self:current() == "-" then
    exp_str = exp_str .. self:current()
    self:advance()
  end

  -- Digits
  while self:current() and self:current():match("[0-9]") do
    exp_str = exp_str .. self:current()
    self:advance()
  end

  local value_str = base_str .. "e" .. exp_str
  local value = tonumber(value_str)
  if not value then
    self.pos = start_pos
    return nil
  end

  return self:token("float", value)
end

--- Lex a basic string (double-quoted)
-- @return table|nil Token or nil if not a string
function Lexer:lex_string_basic()
  if self:current() ~= '"' then
    return nil
  end

  local start_col = self.column
  self:advance() -- Skip opening quote

  -- Check for multi-line string
  if self:current() == '"' and self:peek() == '"' then
    return self:lex_string_ml_basic()
  end

  local value = ""
  while self:current() do
    local ch = self:current()

    if ch == "\\" then
      self:advance()
      local escape = self:current()

      if escape == "b" then
        value = value .. "\b"
      elseif escape == "t" then
        value = value .. "\t"
      elseif escape == "n" then
        value = value .. "\n"
      elseif escape == "f" then
        value = value .. "\f"
      elseif escape == "r" then
        value = value .. "\r"
      elseif escape == '"' then
        value = value .. '"'
      elseif escape == "\\" then
        value = value .. "\\"
      elseif escape == "u" then
        -- Unicode escape \uXXXX
        local hex = ""
        for i = 1, 4 do
          self:advance()
          if not self:current() or not self:current():match("[0-9a-fA-F]") then
            return nil -- Invalid unicode escape
          end
          hex = hex .. self:current()
        end
        value = value .. utf8.char(tonumber(hex, 16))
      elseif escape == "U" then
        -- Unicode escape \UXXXXXXXX
        local hex = ""
        for i = 1, 8 do
          self:advance()
          if not self:current() or not self:current():match("[0-9a-fA-F]") then
            return nil -- Invalid unicode escape
          end
          hex = hex .. self:current()
        end
        value = value .. utf8.char(tonumber(hex, 16))
      else
        -- Unknown escape, treat as literal
        value = value .. escape
      end

      self:advance()
    elseif ch == '"' then
      self:advance() -- Skip closing quote
      return self:token("string_basic", value)
    else
      value = value .. ch
      self:advance()
    end
  end

  return nil -- Unclosed string
end

--- Lex a multi-line basic string
-- @return table Multi-line string token
function Lexer:lex_string_ml_basic()
  self:advance() -- Skip second quote
  self:advance() -- Skip third quote

  local value = ""

  -- Skip first newline if present
  if self:current() == "\r" or self:current() == "\n" then
    if self:current() == "\r" then
      self:advance()
    end
    if self:current() == "\n" then
      self:advance()
    end
  end

  while self:current() do
    local ch = self:current()

    if ch == "\\" then
      self:advance()
      local next_ch = self:current()

      -- Line ending backslash
      if next_ch == "\r" or next_ch == "\n" then
        if next_ch == "\r" then
          self:advance()
        end
        if self:current() == "\n" then
          self:advance()
        end
        -- Skip whitespace until next non-whitespace
        while self:current() == " " or self:current() == "\t" or self:current() == "\r" or self:current() == "\n" do
          self:advance()
        end
      else
        -- Normal escape sequence
        if next_ch == "b" then
          value = value .. "\b"
        elseif next_ch == "t" then
          value = value .. "\t"
        elseif next_ch == "n" then
          value = value .. "\n"
        elseif next_ch == "f" then
          value = value .. "\f"
        elseif next_ch == "r" then
          value = value .. "\r"
        elseif next_ch == '"' then
          value = value .. '"'
        elseif next_ch == "\\" then
          value = value .. "\\"
        else
          value = value .. next_ch
        end
        self:advance()
      end
    elseif ch == '"' then
      if self:peek() == '"' and self:peek(2) == '"' then
        self:advance() -- Skip first quote
        self:advance() -- Skip second quote
        self:advance() -- Skip third quote
        return self:token("string_ml_basic", value)
      else
        value = value .. ch
        self:advance()
      end
    else
      value = value .. ch
      self:advance()
    end
  end

  return nil -- Unclosed string
end

--- Lex a literal string (single-quoted)
-- @return table|nil Token or nil if not a literal string
function Lexer:lex_string_literal()
  if self:current() ~= "'" then
    return nil
  end

  self:advance() -- Skip opening quote

  -- Check for multi-line string
  if self:current() == "'" and self:peek() == "'" then
    return self:lex_string_ml_literal()
  end

  local value = ""
  while self:current() do
    local ch = self:current()
    if ch == "'" then
      self:advance() -- Skip closing quote
      return self:token("string_literal", value)
    else
      value = value .. ch
      self:advance()
    end
  end

  return nil -- Unclosed string
end

--- Lex a multi-line literal string
-- @return table Multi-line literal string token
function Lexer:lex_string_ml_literal()
  self:advance() -- Skip second quote
  self:advance() -- Skip third quote

  local value = ""

  -- Skip first newline if present
  if self:current() == "\r" or self:current() == "\n" then
    if self:current() == "\r" then
      self:advance()
    end
    if self:current() == "\n" then
      self:advance()
    end
  end

  while self:current() do
    local ch = self:current()
    if ch == "'" then
      if self:peek() == "'" and self:peek(2) == "'" then
        self:advance() -- Skip first quote
        self:advance() -- Skip second quote
        self:advance() -- Skip third quote
        return self:token("string_ml_literal", value)
      else
        value = value .. ch
        self:advance()
      end
    else
      value = value .. ch
      self:advance()
    end
  end

  return nil -- Unclosed string
end

--- Lex a comment
-- @return table|nil Token or nil if not a comment
function Lexer:lex_comment()
  if self:current() ~= "#" then
    return nil
  end

  self:advance() -- Skip #
  local value = ""

  while self:current() and self:current() ~= "\r" and self:current() ~= "\n" do
    value = value .. self:current()
    self:advance()
  end

  return self:token("comment", value)
end

--- Get the next token
-- @return table Next token
function Lexer:next_token()
  -- Return peeked token if available
  if self.peeked_token then
    local token = self.peeked_token
    self.peeked_token = nil
    return token
  end

  -- Skip whitespace
  self:skip_whitespace()

  -- Save token start position
  self.token_line = self.line
  self.token_column = self.column

  -- Check for EOF
  if self:is_eof() then
    return self:token("eof", nil)
  end

  local ch = self:current()

  -- Newline
  if ch == "\r" or ch == "\n" then
    if ch == "\r" then
      self:advance()
    end
    if self:current() == "\n" then
      self:advance()
    end
    return self:token("newline", nil)
  end

  -- Structural characters
  if ch == "=" then
    self:advance()
    return self:token("equal", nil)
  end

  if ch == "," then
    self:advance()
    return self:token("comma", nil)
  end

  if ch == "." then
    self:advance()
    return self:token("dot", nil)
  end

  if ch == "{" then
    self:advance()
    return self:token("brace_left", nil)
  end

  if ch == "}" then
    self:advance()
    return self:token("brace_right", nil)
  end

  if ch == "[" then
    self:advance()
    -- Check for double bracket
    if self:current() == "[" then
      self:advance()
      return self:token("bracket_double_left", nil)
    end
    return self:token("bracket_left", nil)
  end

  if ch == "]" then
    self:advance()
    -- Check for double bracket
    if self:current() == "]" then
      self:advance()
      return self:token("bracket_double_right", nil)
    end
    return self:token("bracket_right", nil)
  end

  -- Comment
  if ch == "#" then
    return self:lex_comment()
  end

  -- Strings
  if ch == '"' then
    return self:lex_string_basic()
  end

  if ch == "'" then
    return self:lex_string_literal()
  end

  -- Numbers (try identifier first for boolean/special values)
  local token = self:lex_identifier()
  if token then
    return token
  end

  token = self:lex_number()
  if token then
    return token
  end

  -- Unknown character
  local err = error.ParseError.new(
    string.format("Unexpected character: %s", ch or "EOF"),
    self.line,
    self.column
  )
  error(err)
end

--- Peek at the next token without consuming it
-- @return table Next token
function Lexer:peek_token()
  if not self.peeked_token then
    self.peeked_token = self:next_token()
  end
  return self.peeked_token
end

--- Expect a specific token type
-- @param token_type string Expected token type
-- @return table Token if type matches
-- @raise error if type doesn't match
function Lexer:expect(token_type)
  local token = self:next_token()

  if token.type ~= token_type then
    local err = error.ParseError.new(
      string.format("Expected %s, got %s", token_type, token.type),
      token.line,
      token.column
    )
    error(err)
  end

  return token
end

return Lexer
