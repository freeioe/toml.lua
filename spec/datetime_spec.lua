describe("TOML DateTime", function()
  local datetime

  setup(function()
    package.path = package.path .. ";./src/?.lua"
    datetime = require("toml.datetime")
  end)

  describe("Parsing - Offset Date-Time", function()
    it("parses offset date-time with Z suffix", function()
      local str = "1979-05-27T07:32:00Z"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same("datetime_offset", dt.type)
      assert.is_same(1979, dt.year)
      assert.is_same(5, dt.month)
      assert.is_same(27, dt.day)
      assert.is_same(7, dt.hour)
      assert.is_same(32, dt.min)
      assert.is_same(0, dt.sec)
      assert.is_same("Z", dt.offset)
    end)

    it("parses offset date-time with negative offset", function()
      local str = "1979-05-27T07:32:00-08:00"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same("-08:00", dt.offset)
    end)

    it("parses offset date-time with positive offset", function()
      local str = "1979-05-27T07:32:00+05:30"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same("+05:30", dt.offset)
    end)

    it("parses offset date-time with fractional seconds", function()
      local str = "1979-05-27T07:32:00.123456789Z"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same(123456789, dt.nanosec)
    end)

    it("parses offset date-time with short fractional seconds", function()
      local str = "1979-05-27T07:32:00.123Z"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same(123000000, dt.nanosec)
    end)
  end)

  describe("Parsing - Local Date-Time", function()
    it("parses local date-time", function()
      local str = "1979-05-27T07:32:00"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same("datetime_local", dt.type)
      assert.is_same(1979, dt.year)
      assert.is_same(5, dt.month)
      assert.is_same(27, dt.day)
      assert.is_same(7, dt.hour)
      assert.is_same(32, dt.min)
      assert.is_same(0, dt.sec)
    end)

    it("parses local date-time with fractional seconds", function()
      local str = "1979-05-27T07:32:00.999999"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same(999999000, dt.nanosec)
    end)
  end)

  describe("Parsing - Local Date", function()
    it("parses local date", function()
      local str = "1979-05-27"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same("date_local", dt.type)
      assert.is_same(1979, dt.year)
      assert.is_same(5, dt.month)
      assert.is_same(27, dt.day)
      assert.is_nil(dt.hour)
    end)
  end)

  describe("Parsing - Local Time", function()
    it("parses local time", function()
      local str = "07:32:00"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same("time_local", dt.type)
      assert.is_same(7, dt.hour)
      assert.is_same(32, dt.min)
      assert.is_same(0, dt.sec)
      assert.is_nil(dt.year)
    end)

    it("parses local time with fractional seconds", function()
      local str = "07:32:00.123456"
      local dt = datetime.parse(str)

      assert.is_not_nil(dt)
      assert.is_same(123456000, dt.nanosec)
    end)
  end)

  describe("Serialization", function()
    it("serializes offset date-time", function()
      local dt = {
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

      local result = datetime.serialize(dt)
      assert.is_same("1979-05-27T07:32:00Z", result)
    end)

    it("serializes offset date-time with fractional seconds", function()
      local dt = {
        type = "datetime_offset",
        year = 1979,
        month = 5,
        day = 27,
        hour = 7,
        min = 32,
        sec = 0,
        nanosec = 123456789,
        offset = "Z"
      }

      local result = datetime.serialize(dt)
      assert.is_same("1979-05-27T07:32:00.123456789Z", result)
    end)

    it("serializes offset date-time with custom offset", function()
      local dt = {
        type = "datetime_offset",
        year = 1979,
        month = 5,
        day = 27,
        hour = 7,
        min = 32,
        sec = 0,
        nanosec = 0,
        offset = "-08:00"
      }

      local result = datetime.serialize(dt)
      assert.is_same("1979-05-27T07:32:00-08:00", result)
    end)

    it("serializes local date-time", function()
      local dt = {
        type = "datetime_local",
        year = 1979,
        month = 5,
        day = 27,
        hour = 7,
        min = 32,
        sec = 0,
        nanosec = 0
      }

      local result = datetime.serialize(dt)
      assert.is_same("1979-05-27T07:32:00", result)
    end)

    it("serializes local date", function()
      local dt = {
        type = "date_local",
        year = 1979,
        month = 5,
        day = 27
      }

      local result = datetime.serialize(dt)
      assert.is_same("1979-05-27", result)
    end)

    it("serializes local time", function()
      local dt = {
        type = "time_local",
        hour = 7,
        min = 32,
        sec = 0,
        nanosec = 0
      }

      local result = datetime.serialize(dt)
      assert.is_same("07:32:00", result)
    end)

    it("serializes time with fractional seconds", function()
      local dt = {
        type = "time_local",
        hour = 7,
        min = 32,
        sec = 0,
        nanosec = 123456000
      }

      local result = datetime.serialize(dt)
      assert.is_same("07:32:00.123456", result)
    end)
  end)

  describe("Roundtrip", function()
    it("roundtrips offset date-time", function()
      local original = "1979-05-27T07:32:00.123456Z"
      local dt = datetime.parse(original)
      local serialized = datetime.serialize(dt)

      assert.is_same(original, serialized)
    end)

    it("roundtrips local date-time", function()
      local original = "1979-05-27T07:32:00"
      local dt = datetime.parse(original)
      local serialized = datetime.serialize(dt)

      assert.is_same(original, serialized)
    end)

    it("roundtrips local date", function()
      local original = "1979-05-27"
      local dt = datetime.parse(original)
      local serialized = datetime.serialize(dt)

      assert.is_same(original, serialized)
    end)

    it("roundtrips local time", function()
      local original = "07:32:00.999999"
      local dt = datetime.parse(original)
      local serialized = datetime.serialize(dt)

      assert.is_same(original, serialized)
    end)
  end)

  describe("Validation", function()
    it("validates correct offset date-time", function()
      local dt = {
        type = "datetime_offset",
        year = 1979,
        month = 5,
        day = 27,
        hour = 7,
        min = 32,
        sec = 0,
        offset = "Z"
      }

      assert.is_true(datetime.validate(dt))
    end)

    it("validates correct local date", function()
      local dt = {
        type = "date_local",
        year = 1979,
        month = 5,
        day = 27
      }

      assert.is_true(datetime.validate(dt))
    end)

    it("rejects invalid month", function()
      local dt = {
        type = "date_local",
        year = 1979,
        month = 13,
        day = 27
      }

      assert.is_false(datetime.validate(dt))
    end)

    it("rejects invalid day", function()
      local dt = {
        type = "date_local",
        year = 1979,
        month = 5,
        day = 32
      }

      assert.is_false(datetime.validate(dt))
    end)

    it("rejects invalid hour", function()
      local dt = {
        type = "time_local",
        hour = 24,
        min = 0,
        sec = 0
      }

      assert.is_false(datetime.validate(dt))
    end)
  end)

  describe("Utility functions", function()
    it("creates current datetime", function()
      local dt = datetime.now()

      assert.is_not_nil(dt)
      assert.is_same("datetime_offset", dt.type)
      assert.is_not_nil(dt.year)
      assert.is_not_nil(dt.month)
      assert.is_not_nil(dt.day)
    end)
  end)
end)
