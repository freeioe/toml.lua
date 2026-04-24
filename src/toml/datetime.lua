--- TOML DateTime Parser and Serializer
-- Handles RFC 3339 date-time formats for TOML 1.0.0

local datetime = {}

--- DateTime types
local TYPE_OFFSET = "datetime_offset"
local TYPE_LOCAL = "datetime_local"
local TYPE_DATE = "date_local"
local TYPE_TIME = "time_local"

--- Parse an offset date-time (RFC 3339 with offset)
-- Format: 1979-05-27T07:32:00Z or 1979-05-27T07:32:00.123456-08:00
-- @param str string DateTime string
-- @return table|nil Parsed datetime or nil on error
function datetime.parse_offset(str)
  -- Pattern: YYYY-MM-DDTHH:MM:SS[.ffffffff]Z
  -- Pattern: YYYY-MM-DDTHH:MM:SS[.ffffffff]±HH:MM
  local pattern = "^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)%.?(%d*)Z?$"
  local year, month, day, hour, min, sec, frac = str:match(pattern)

  if year then
    return {
      type = TYPE_OFFSET,
      year = tonumber(year),
      month = tonumber(month),
      day = tonumber(day),
      hour = tonumber(hour),
      min = tonumber(min),
      sec = tonumber(sec),
      nanosec = datetime._parse_frac(frac),
      offset = "Z"
    }
  end

  -- Try with offset ±HH:MM
  pattern = "^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)%.?(%d*)([+-])(%d%d):(%d%d)$"
  year, month, day, hour, min, sec, frac, sign, off_hour, off_min = str:match(pattern)

  if year then
    return {
      type = TYPE_OFFSET,
      year = tonumber(year),
      month = tonumber(month),
      day = tonumber(day),
      hour = tonumber(hour),
      min = tonumber(min),
      sec = tonumber(sec),
      nanosec = datetime._parse_frac(frac),
      offset = string.format("%s%02d:%02d", sign, tonumber(off_hour), tonumber(off_min))
    }
  end

  return nil
end

--- Parse a local date-time (RFC 3339 without offset)
-- Format: 1979-05-27T07:32:00.123456
-- @param str string DateTime string
-- @return table|nil Parsed datetime or nil on error
function datetime.parse_local(str)
  -- Pattern: YYYY-MM-DDTHH:MM:SS[.ffffffff]
  local pattern = "^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)%.?(%d*)$"
  local year, month, day, hour, min, sec, frac = str:match(pattern)

  if year then
    return {
      type = TYPE_LOCAL,
      year = tonumber(year),
      month = tonumber(month),
      day = tonumber(day),
      hour = tonumber(hour),
      min = tonumber(min),
      sec = tonumber(sec),
      nanosec = datetime._parse_frac(frac)
    }
  end

  return nil
end

--- Parse a local date
-- Format: 1979-05-27
-- @param str string Date string
-- @return table|nil Parsed date or nil on error
function datetime.parse_date(str)
  -- Pattern: YYYY-MM-DD
  local pattern = "^(%d%d%d%d)%-(%d%d)%-(%d%d)$"
  local year, month, day = str:match(pattern)

  if year then
    return {
      type = TYPE_DATE,
      year = tonumber(year),
      month = tonumber(month),
      day = tonumber(day)
    }
  end

  return nil
end

--- Parse a local time
-- Format: 07:32:00.123456
-- @param str string Time string
-- @return table|nil Parsed time or nil on error
function datetime.parse_time(str)
  -- Pattern: HH:MM:SS[.ffffffff]
  local pattern = "^(%d%d):(%d%d):(%d%d)%.?(%d*)$"
  local hour, min, sec, frac = str:match(pattern)

  if hour then
    return {
      type = TYPE_TIME,
      hour = tonumber(hour),
      min = tonumber(min),
      sec = tonumber(sec),
      nanosec = datetime._parse_frac(frac)
    }
  end

  return nil
end

--- Parse any TOML datetime format
-- @param str string DateTime string
-- @return table|nil Parsed datetime or nil on error
function datetime.parse(str)
  -- Check for T separator (datetime vs date/time)
  local has_t = str:find("T") ~= nil

  -- Check for offset indicator
  local has_offset = str:match("[+-]%d%d:%d%d$") or str:match("Z$")

  -- Parse based on format
  if has_t then
    -- Has T: date-time
    if has_offset then
      return datetime.parse_offset(str)
    else
      return datetime.parse_local(str)
    end
  else
    -- No T: either date or time
    -- Try date first (YYYY-MM-DD pattern)
    if str:match("^%d%d%d%d%-%d%d%-%d%d$") then
      return datetime.parse_date(str)
    else
      return datetime.parse_time(str)
    end
  end
end

--- Parse fractional seconds to nanoseconds
-- @param frac string Fractional part (may be empty)
-- @return number Nanoseconds (0-999999999)
function datetime._parse_frac(frac)
  if not frac or frac == "" then
    return 0
  end

  -- Pad or truncate to 9 digits (nanoseconds)
  frac = frac .. string.rep("0", 9 - #frac):sub(1, 9 - #frac)
  frac = frac:sub(1, 9)

  return tonumber(frac) or 0
end

--- Serialize a datetime table to TOML format
-- @param dt table DateTime table
-- @return string|nil TOML datetime string or nil on error
function datetime.serialize(dt)
  if not dt or not dt.type then
    return nil
  end

  if dt.type == TYPE_OFFSET then
    return datetime._serialize_offset(dt)
  elseif dt.type == TYPE_LOCAL then
    return datetime._serialize_local(dt)
  elseif dt.type == TYPE_DATE then
    return datetime._serialize_date(dt)
  elseif dt.type == TYPE_TIME then
    return datetime._serialize_time(dt)
  end

  return nil
end

--- Serialize offset date-time to TOML format
-- @param dt table DateTime table
-- @return string TOML datetime string
function datetime._serialize_offset(dt)
  local date_part = string.format("%04d-%02d-%02d", dt.year, dt.month, dt.day)
  local time_part = string.format("%02d:%02d:%02d", dt.hour, dt.min, dt.sec)

  local result = date_part .. "T" .. time_part

  -- Add fractional seconds if present
  if dt.nanosec and dt.nanosec > 0 then
    result = result .. string.format(".%09d", dt.nanosec):gsub("0+$", "")
  end

  -- Add offset
  if dt.offset then
    result = result .. dt.offset
  else
    result = result .. "Z"
  end

  return result
end

--- Serialize local date-time to TOML format
-- @param dt table DateTime table
-- @return string TOML datetime string
function datetime._serialize_local(dt)
  local date_part = string.format("%04d-%02d-%02d", dt.year, dt.month, dt.day)
  local time_part = string.format("%02d:%02d:%02d", dt.hour, dt.min, dt.sec)

  local result = date_part .. "T" .. time_part

  -- Add fractional seconds if present
  if dt.nanosec and dt.nanosec > 0 then
    result = result .. string.format(".%09d", dt.nanosec):gsub("0+$", "")
  end

  return result
end

--- Serialize local date to TOML format
-- @param dt table Date table
-- @return string TOML date string
function datetime._serialize_date(dt)
  return string.format("%04d-%02d-%02d", dt.year, dt.month, dt.day)
end

--- Serialize local time to TOML format
-- @param dt table Time table
-- @return string TOML time string
function datetime._serialize_time(dt)
  local result = string.format("%02d:%02d:%02d", dt.hour, dt.min, dt.sec)

  -- Add fractional seconds if present
  if dt.nanosec and dt.nanosec > 0 then
    result = result .. string.format(".%09d", dt.nanosec):gsub("0+$", "")
  end

  return result
end

--- Validate a datetime table
-- @param dt table DateTime table
-- @return boolean True if valid
function datetime.validate(dt)
  if not dt or not dt.type then
    return false
  end

  -- Check required fields based on type
  if dt.type == TYPE_OFFSET or dt.type == TYPE_LOCAL then
    if not dt.year or not dt.month or not dt.day then
      return false
    end
    if not dt.hour or not dt.min or not dt.sec then
      return false
    end
  elseif dt.type == TYPE_DATE then
    if not dt.year or not dt.month or not dt.day then
      return false
    end
  elseif dt.type == TYPE_TIME then
    if not dt.hour or not dt.min or not dt.sec then
      return false
    end
  else
    return false
  end

  -- Validate ranges
  if dt.month and (dt.month < 1 or dt.month > 12) then
    return false
  end

  if dt.day and (dt.day < 1 or dt.day > 31) then
    return false
  end

  if dt.hour and (dt.hour < 0 or dt.hour > 23) then
    return false
  end

  if dt.min and (dt.min < 0 or dt.min > 59) then
    return false
  end

  if dt.sec and (dt.sec < 0 or dt.sec > 60) then -- 60 for leap second
    return false
  end

  if dt.nanosec and (dt.nanosec < 0 or dt.nanosec > 999999999) then
    return false
  end

  return true
end

--- Create a current offset date-time
-- @return table DateTime table for now (UTC)
function datetime.now()
  local now = os.time(os.date("!*t"))  -- UTC
  local date = os.date("!*t", now)

  return {
    type = TYPE_OFFSET,
    year = date.year,
    month = date.month,
    day = date.day,
    hour = date.hour,
    min = date.min,
    sec = date.sec,
    nanosec = 0,
    offset = "Z"
  }
end

-- Export type constants
datetime.TYPE_OFFSET = TYPE_OFFSET
datetime.TYPE_LOCAL = TYPE_LOCAL
datetime.TYPE_DATE = TYPE_DATE
datetime.TYPE_TIME = TYPE_TIME

return datetime
