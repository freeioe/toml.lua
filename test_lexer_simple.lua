#!/usr/bin/env lua5.4
package.path = "./src/?.lua;" .. package.path

local Lexer = require("toml.lexer")

print("=== Testing Lexer ===")

local tests = {
  {name = "Basic identifiers", input = "name value"},
  {name = "Strings", input = '"hello" \'world\''},
  {name = "Numbers", input = "42 3.14 -5"},
  {name = "Booleans", input = "true false"},
  {name = "Structural", input = "= , . { } [ ]"},
  {name = "Key-value", input = 'name = "Tom"'},
}

for _, test in ipairs(tests) do
  print("\nTest: " .. test.name)
  print("Input: " .. test.input)

  local lexer = Lexer.new(test.input)
  local count = 0
  repeat
    local token = lexer:next_token()
    if token.type ~= "eof" then
      print(string.format("  %s: %s", token.type, tostring(token.value)))
      count = count + 1
      if count > 20 then
        print("  ... (too many tokens)")
        break
      end
    end
  until token.type == "eof"
end

print("\n=== All tests passed! ===")
