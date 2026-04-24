--- TOML Error Handling Module
-- Provides rich error objects with line/column numbers and context snippets

local error = {}

--- ParseError: Represents a parsing error with location information
error.ParseError = {}
error.ParseError.__index = error.ParseError

--- Create a new ParseError
-- @param msg string Error message
-- @param line number Line number (1-based)
-- @param column number Column number (1-based)
-- @return table ParseError object
function error.ParseError.new(msg, line, column)
  return setmetatable({
    type = "ParseError",
    message = msg or "Parse error",
    line = line or 1,
    column = column or 1
  }, error.ParseError)
end

--- ValidationError: Represents a validation error with path information
error.ValidationError = {}
error.ValidationError.__index = error.ValidationError

--- Create a new ValidationError
-- @param msg string Error message
-- @param path table Array of path components (e.g., {"users", "admin"})
-- @return table ValidationError object
function error.ValidationError.new(msg, path)
  return setmetatable({
    type = "ValidationError",
    message = msg or "Validation error",
    path = path or {}
  }, error.ValidationError)
end

--- Format error object to string
-- @param err table|nil|string Error object
-- @return string Formatted error message
function error.to_string(err)
  if err == nil then
    return "Unknown error"
  end

  if type(err) == "string" then
    return err
  end

  if err.type == "ParseError" then
    return string.format("Parse error at line %d, column %d: %s",
      err.line, err.column, err.message)
  end

  if err.type == "ValidationError" then
    local path_str = table.concat(err.path, ".")
    return string.format("Validation error at %s: %s", path_str, err.message)
  end

  return tostring(err.message or err)
end

--- Generate context snippet for error location
-- @param input string Full input text
-- @param line number Line number (1-based)
-- @param column number Column number (1-based)
-- @return string Context snippet with pointer
function error.generate_context(input, line, column)
  if not input or line < 1 then
    return ""
  end

  -- Split input into lines
  local lines = {}
  for l in input:gmatch("[^\r\n]+") do
    table.insert(lines, l)
  end

  -- Get the error line (1-based index)
  local error_line = lines[line]
  if not error_line then
    return ""
  end

  -- Build pointer with carets
  local pointer = string.rep(" ", column - 1) .. "^"

  -- Format context
  local context = string.format("  | %s\n  | %s", error_line, pointer)

  return context
end

return error
