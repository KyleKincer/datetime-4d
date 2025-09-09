# DateTime 4D

A 4D library providing immutable UTC date/time handling and duration calculations.

## Classes

### cs.DateTime
Immutable UTC date/time value stored as milliseconds since Unix epoch (1970-01-01T00:00:00.000Z).

**Factory Methods:**
- `now()` - Current moment in UTC
- `fromEpochMilliseconds()` - From Unix epoch milliseconds 
- `fromUTCParts()` - From individual UTC components
- `fromIsoUtcString()` - Parse ISO 8601 UTC string
- `fromLocal()` - Convert from local 4D Date/Time

**Operations:**
- Arithmetic: `plusDays()`, `plusHours()`, `plusMinutes()`, `plusSeconds()`, `plusMilliseconds()`
- Comparison: `equals()`, `isBefore()`, `isAfter()`, `compareTo()`
- Formatting: `toISOString()`, `toISODate()`, `toISOTime()`
- Conversion: `toLocalDate()`, `toLocalTime()`

### cs.Duration
Represents a time span with days, hours, minutes, seconds, and milliseconds components.

## Usage

```4d
// Current time
var $now : cs.DateTime
$now:=cs.DateTime.new().now()

// Add 5 days
var $future : cs.DateTime  
$future:=$now.plusDays(5)

// Calculate difference
var $diff : cs.Duration
$diff:=$future.minus($now)

// Format output
Alert($now.toISOString())  // "2025-04-23T18:15:30.123Z"
```

All operations maintain UTC internally, converting to local 4D types only when explicitly requested.