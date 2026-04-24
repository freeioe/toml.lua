describe("TOML DateTime Integration", function()
  local toml

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    toml = require("toml")
  end)

  describe("Parsing datetime values", function()
    it("parses offset date-time", function()
      local toml_string = 'dob = 1979-05-27T07:32:00Z'
      local data = toml.parse(toml_string)

      assert.is_not_nil(data.dob)
      assert.is_same("table", type(data.dob))
      assert.is_same("datetime_offset", data.dob.type)
      assert.is_same(1979, data.dob.year)
      assert.is_same(5, data.dob.month)
      assert.is_same(27, data.dob.day)
    end)

    it("parses local date-time", function()
      local toml_string = 'meeting = 1979-05-27T07:32:00'
      local data = toml.parse(toml_string)

      assert.is_not_nil(data.meeting)
      assert.is_same("datetime_local", data.meeting.type)
      assert.is_same(1979, data.meeting.year)
    end)

    it("parses local date", function()
      local toml_string = 'start_date = 1979-05-27'
      local data = toml.parse(toml_string)

      assert.is_not_nil(data.start_date)
      assert.is_same("date_local", data.start_date.type)
      assert.is_same(1979, data.start_date.year)
      assert.is_same(5, data.start_date.month)
      assert.is_same(27, data.start_date.day)
      assert.is_nil(data.start_date.hour)
    end)

    it("parses local time", function()
      local toml_string = 'alarm = 07:32:00'
      local data = toml.parse(toml_string)

      assert.is_not_nil(data.alarm)
      assert.is_same("time_local", data.alarm.type)
      assert.is_same(7, data.alarm.hour)
      assert.is_same(32, data.alarm.min)
      assert.is_same(0, data.alarm.sec)
    end)

    it("parses datetime with fractional seconds", function()
      local toml_string = 'timestamp = 1979-05-27T07:32:00.123456Z'
      local data = toml.parse(toml_string)

      assert.is_not_nil(data.timestamp)
      assert.is_same(123456000, data.timestamp.nanosec)
    end)
  end)

  describe("Encoding datetime values", function()
    it("encodes offset date-time", function()
      local data = {
        dob = {
          type = "datetime_offset",
          year = 1979,
          month = 5,
          day = 27,
          hour = 7,
          min = 32,
          sec = 0,
          nanosec = 0,
          offset = "Z"
        }
      }

      local toml_string = toml.encode(data)
      assert.is_true(string.find(toml_string, '1979%-05%-27T07:32:00Z') ~= nil)
    end)

    it("encodes local date-time", function()
      local data = {
        meeting = {
          type = "datetime_local",
          year = 1979,
          month = 5,
          day = 27,
          hour = 7,
          min = 32,
          sec = 0
        }
      }

      local toml_string = toml.encode(data)
      assert.is_true(string.find(toml_string, '1979%-05%-27T07:32:00') ~= nil)
    end)

    it("encodes local date", function()
      local data = {
        start_date = {
          type = "date_local",
          year = 1979,
          month = 5,
          day = 27
        }
      }

      local toml_string = toml.encode(data)
      assert.is_true(string.find(toml_string, '1979%-05%-27') ~= nil)
    end)

    it("encodes local time", function()
      local data = {
        alarm = {
          type = "time_local",
          hour = 7,
          min = 32,
          sec = 0
        }
      }

      local toml_string = toml.encode(data)
      assert.is_true(string.find(toml_string, '07:32:00') ~= nil)
    end)
  end)

  describe("Roundtrip datetime", function()
    it("roundtrips offset date-time", function()
      local original = 'dob = 1979-05-27T07:32:00Z'
      local parsed = toml.parse(original)
      local encoded = toml.encode(parsed)

      local reparsed = toml.parse(encoded)

      assert.is_same(parsed.dob.year, reparsed.dob.year)
      assert.is_same(parsed.dob.month, reparsed.dob.month)
      assert.is_same(parsed.dob.day, reparsed.dob.day)
    end)

    it("roundtrips local date", function()
      local original = 'date = 1979-05-27'
      local parsed = toml.parse(original)
      local encoded = toml.encode(parsed)

      local reparsed = toml.parse(encoded)

      assert.is_same(parsed.date.year, reparsed.date.year)
      assert.is_same(parsed.date.month, reparsed.date.month)
      assert.is_same(parsed.date.day, reparsed.date.day)
    end)
  end)

  describe("Complex documents with datetime", function()
    it("parses document with multiple datetime types", function()
      local toml_string = [[
# User information
dob = 1979-05-27T07:32:00-08:00
last_login = 1979-05-27T07:32:00.123456Z

# Schedule
start_date = 1979-05-27
meeting_time = 14:30:00
]]

      local data = toml.parse(toml_string)

      assert.is_not_nil(data.dob)
      assert.is_not_nil(data.last_login)
      assert.is_not_nil(data.start_date)
      assert.is_not_nil(data.meeting_time)

      assert.is_same("datetime_offset", data.dob.type)
      assert.is_same("date_local", data.start_date.type)
      assert.is_same("time_local", data.meeting_time.type)
    end)
  end)
end)
