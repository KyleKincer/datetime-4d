# Class: cs.DateTime  

Description  
This class represents an immutable UTC date/time value stored as milliseconds since the Unix epoch (1970-01-01T00:00:00.000Z).  All arithmetic and formatting is performed in UTC; conversion methods produce local 4D `Date` and `Time` values as needed.

Property  
| Name     | Type | Description                                      |
|----------|------|--------------------------------------------------|
| epochMs  | Real | Milliseconds since 1970-01-01T00:00:00.000Z UTC  |

## Class constructor  
```4D
Class constructor()
```
Creates an “empty” instance.  In practice you’ll use one of the factory methods below to initialize `epochMs`.

> TIP  
> Use the factory methods (`now`, `fromEpochMilliseconds`, etc.) instead of calling `new()` directly.

## Instance Factory Methods  
Use these methods to create a properly initialized `cs.DateTime`.

### Function now  
```4D
Function now() : cs.DateTime
```
Returns a `cs.DateTime` representing the current moment in UTC.

Return  
| Type          | Description               |
|---------------|---------------------------|
| cs.DateTime   | Now in UTC                |

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().now()
Alert("Now in UTC: "+$dt.toISOString())
```

### Function fromEpochMilliseconds  
```4D
Function fromEpochMilliseconds($ms : Real) : cs.DateTime
```
Creates a `cs.DateTime` from milliseconds since the Unix epoch (UTC).

Parameters  
| Name | Type | in/out | Description                    |
|------|------|--------|--------------------------------|
| $ms  | Real | in     | Milliseconds since 1970-01-01Z |

Return  
| Type          | Description         |
|---------------|---------------------|
| cs.DateTime   | Instance at `$ms`   |

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().fromEpochMilliseconds(1609459200000)  // 2021-01-01T00:00:00Z
```  

### Function fromUTCParts  
```4D
Function fromUTCParts(\
  $year : Integer; \
  $month : Integer; \
  $day : Integer; \
  $hours : Integer; \
  $minutes : Integer; \
  $seconds : Integer; \
  $millisecond : Integer\
) : cs.DateTime
```
Creates a `cs.DateTime` from individual UTC components.

Parameters  
| Name         | Type    | in/out | Description            |
|--------------|---------|--------|------------------------|
| $year        | Integer | in     | Full year (e.g. 2025)  |
| $month       | Integer | in     | 1–12                   |
| $day         | Integer | in     | 1–31                   |
| $hours       | Integer | in     | 0–23                   |
| $minutes     | Integer | in     | 0–59                   |
| $seconds     | Integer | in     | 0–59                   |
| $millisecond | Integer | in     | 0–999                  |

Return  
| Type        | Description         |
|-------------|---------------------|
| cs.DateTime | Instance at parts   |

Example  
```4D
// 2025-04-23T12:30:45.250Z
var $dt : cs.DateTime
$dt:=cs.DateTime.new().fromUTCParts(2025;4;23;12;30;45;250)
```  

### Function fromIsoUtcString  
```4D
Function fromIsoUtcString($isoString : Text) : cs.DateTime
```
Parses an ISO 8601 UTC string (`"YYYY-MM-DDTHH:mm:ss[.sss]Z"`) into a `cs.DateTime`.  
Returns epoch start if parsing fails.

Parameters  
| Name       | Type | in/out | Description             |
|------------|------|--------|-------------------------|
| $isoString | Text | in     | ISO 8601 UTC string     |

Return  
| Type        | Description         |
|-------------|---------------------|
| cs.DateTime | Parsed or epoch(0)  |

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().fromIsoUtcString("2025-04-23T12:30:45.250Z")
```  

### Function fromLocal  
```4D
Function fromLocal(\
  $localDate : Date; \
  $localTime : Time; \
  $millisecond : Integer\
) : cs.DateTime
```
Creates a UTC `cs.DateTime` from a local 4D `Date` and optional `Time`/milliseconds.

Parameters  
| Name         | Type    | in/out | Description                          |
|--------------|---------|--------|--------------------------------------|
| $localDate   | Date    | in     | Local 4D date                        |
| $localTime   | Time    | in     | Local 4D time (defaults midnight)    |
| $millisecond | Integer | in     | Additional ms (defaults 0)           |

Return  
| Type        | Description         |
|-------------|---------------------|
| cs.DateTime | UTC equivalent      |

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().fromLocal(!11-14-1994!; ?12:00:00?; 123)
```

## Getters  
Each returns the corresponding UTC field.

| Function     | Returns    |
|--------------|------------|
| get year     | Integer    |
| get month    | Integer    |
| get day      | Integer    |
| get hours    | Integer    |
| get minutes  | Integer    |
| get seconds  | Integer    |
| get millisecond | Integer  |

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().now()
Alert("Year: "+String($dt.year))
```

## ISO Formatting (UTC)  

### Function toISODate  
```4D
Function toISODate() : Text
```
Returns `"YYYY-MM-DD"`.

### Function toISOTime  
```4D
Function toISOTime() : Text
```
Returns `"HH:mm:ss.sss"`.

### Function toISOString  
```4D
Function toISOString() : Text
```
Returns full UTC timestamp `"YYYY-MM-DDTHH:mm:ss.sssZ"`.

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().now()
Alert($dt.toISOString())  // e.g. "2025-04-23T18:15:30.123Z"
```

## Conversion to 4D Date/Time Types  

### Function toLocalDate  
```4D
Function toLocalDate() : Date
```
Converts UTC to local 4D `Date`.

### Function toLocalTime  
```4D
Function toLocalTime() : Time
```
Converts UTC to local 4D `Time`.

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().now()
Alert("Local Date: "+String($dt.toLocalDate()))
Alert("Local Time: "+String($dt.toLocalTime()))
```

## Arithmetic  

### Function plusMilliseconds  
```4D
Function plusMilliseconds($n : Real) : cs.DateTime
```

### Function plusSeconds  
```4D
Function plusSeconds($n : Integer) : cs.DateTime
```

### Function plusMinutes  
```4D
Function plusMinutes($n : Integer) : cs.DateTime
```

### Function plusHours  
```4D
Function plusHours($n : Integer) : cs.DateTime
```

### Function plusDays  
```4D
Function plusDays($n : Integer) : cs.DateTime
```

### Function plusDuration  
```4D
Function plusDuration($duration : cs.Duration) : cs.DateTime
```

### Function minusDuration  
```4D
Function minusDuration($duration : cs.Duration) : cs.DateTime
```

Example  
```4D
var $dt : cs.DateTime
$dt:=cs.DateTime.new().now().plusDays(1)
Alert($dt.toISOString()) // Tomorrow same time
```

## Difference  

### Function minus  
```4D
Function minus($other : cs.DateTime) : cs.Duration
```
Returns a duration representing `This – other`.

### Function compareTo  
```4D
Function compareTo($other : cs.DateTime) : Real
```
Milliseconds difference (`>0` if `This` is after).

## Comparison  

| Function    | Description                         |
|-------------|-------------------------------------|
| equals      | `True` if same instant              |
| isBefore    | `True` if `This` < `other`          |
| isAfter     | `True` if `This` > `other`          |

Example  
```4D
var $a;$b : cs.DateTime
$a:=cs.DateTime.new().now()
$b:=a.plusSeconds(30)
If ($a.isBefore($b))
  Alert("A is before B by "+String($b.compareTo($a))+" ms")
End if
```
