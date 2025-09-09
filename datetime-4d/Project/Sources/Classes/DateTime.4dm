//-----------------------------------------------------------------------------
// cs.DateTime class
//-----------------------------------------------------------------------------
property epochMs : Real  // Stores milliseconds since 1970-01-01T00:00:00.000Z

Class constructor()
	
	//-----------------------------------------------------------------------------
	//  Instance Factory Methods (Use these to create instances)
	//-----------------------------------------------------------------------------
	
	// Creates a DateTime representing the current moment in UTC
Function now() : cs.DateTime
	var $msNow : Real
	var $dt : cs.DateTime
	$msNow:=This.__calculateNowEpochMs()
	// Use fromEpochMilliseconds to create the final instance
	$dt:=This.fromEpochMilliseconds($msNow)
	return $dt
	
	// Creates a DateTime from milliseconds since the Unix epoch (UTC)
Function fromEpochMilliseconds($ms : Real)->$dt : cs.DateTime
	$dt:=cs.DateTime.new()
	// Set the core property
	$dt.epochMs:=$ms
	// Return the configured instance
	return $dt
	
	// Creates a DateTime from individual UTC date/time components
Function fromUTCParts(\
$year : Integer; \
$month : Integer; \
$day : Integer; \
$hours : Integer; \
$minutes : Integer; \
$seconds : Integer; \
$millisecond : Integer\
) : cs.DateTime
	var $ms : Real
	var $dt : cs.DateTime
	// Calculate the epoch milliseconds from the parts
	$ms:=This.__computeEpochMs($year; $month; $day; $hours; $minutes; $seconds; $millisecond)
	// Use fromEpochMilliseconds to create the final instance
	$dt:=This.fromEpochMilliseconds($ms)
	return $dt
	
	// Creates a DateTime by parsing an ISO 8601 UTC string (e.g., "YYYY-MM-DDTHH:mm:ss.sssZ")
Function fromIsoUtcString($isoString : Text)->$dt : cs.DateTime
	var $y; $mo; $d : Integer
	var $h; $mi; $s; $msI : Integer
	var $ms : Real
	var $len : Integer
	var $msStr : Text
	var $dateTimePart : Text
	var $milliSeparatorPos : Integer
	
	$ms:=0  // Default to epoch start if parsing fails
	
	If ($isoString#Null)
		$len:=Length($isoString)
		// Basic format check: YYYY-MM-DDTHH:mm:ss...Z
		// Minimum length is 20 ("YYYY-MM-DDTHH:mm:ssZ")
		// Maximum typical length is 24 ("YYYY-MM-DDTHH:mm:ss.sssZ")
		If (($len>=20) && (Substring($isoString; $len; 1)="Z") && (Substring($isoString; 11; 1)="T"))
			$y:=Num(Substring($isoString; 1; 4))
			$mo:=Num(Substring($isoString; 6; 2))
			$d:=Num(Substring($isoString; 9; 2))
			$h:=Num(Substring($isoString; 12; 2))
			$mi:=Num(Substring($isoString; 15; 2))
			$s:=Num(Substring($isoString; 18; 2))
			
			// Check for milliseconds part
			$dateTimePart:=Substring($isoString; 1; $len-1)  // Part before 'Z'
			$milliSeparatorPos:=Position("."; $dateTimePart)
			
			If ($milliSeparatorPos=20)  // Milliseconds are present (after ss)
				$msStr:=Substring($dateTimePart; 21)  // Get ms part (1 to 3 digits)
				If (Length($msStr)>0)
					// Pad milliseconds if needed (e.g., .1 -> 100, .12 -> 120)
					While (Length($msStr)<3)
						$msStr:=$msStr+"0"
					End while 
					$msI:=Num($msStr)
				Else 
					$msI:=0  // Case like "....T12:34:56.Z"
				End if 
			Else 
				$msI:=0  // No milliseconds part
			End if 
			
			// Validate numeric components (basic check)
			If (($y>0) && ($mo>=1) && ($mo<=12) && ($d>=1) && ($d<=31) && \
				($h>=0) && ($h<=23) && ($mi>=0) && ($mi<=59) && \
				($s>=0) && ($s<=59) && ($msI>=0) && ($msI<=999))
				// If basic validation passes, compute epoch ms
				$ms:=This.__computeEpochMs($y; $mo; $d; $h; $mi; $s; $msI)
			End if 
		End if 
	End if 
	
	$dt:=This.fromEpochMilliseconds($ms)
	return $dt
	
	// Creates a DateTime (UTC) from a local 4D Date and optional local Time/milliseconds
Function fromLocal($localDate : Date; $localTime : Time; $millisecond : Integer)->$dt : cs.DateTime
	var $t : Time
	var $msPart : Integer
	var $utcIsoString : Text
	var $finalMs : Real
	
	If ($localDate#Null)
		// Default time to midnight if not provided
		$t:=($localTime=Null) ? 0 : $localTime
		// Default milliseconds to 0 if not provided
		$msPart:=($millisecond=Null) ? 0 : $millisecond
		
		// Use 4D's String function to convert local date/time to UTC ISO string (ends in 'Z')
		// This string will NOT contain milliseconds.
		$utcIsoString:=String($localDate; ISO date GMT; $t)
		
		If ($utcIsoString#"")
			// Parse the base UTC string (without milliseconds)
			var $tempDt : cs.DateTime
			$tempDt:=cs.DateTime.new().fromIsoUtcString($utcIsoString)
			$finalMs:=$tempDt.epochMs+$msPart
			
		End if 
	End if 
	
	$dt:=This.fromEpochMilliseconds($finalMs)
	return $dt
	
	// Internal helper to calculate epochMs for 'now'
Function __calculateNowEpochMs()->$ms : Real
	var $ts : Text
	var $y; $mo; $d : Integer
	var $h; $mi; $s; $msI : Integer
	// Timestamp() gives you an ISO8601 Z string in UTC
	$ts:=Timestamp
	$y:=Num(Substring($ts; 1; 4))
	$mo:=Num(Substring($ts; 6; 2))
	$d:=Num(Substring($ts; 9; 2))
	$h:=Num(Substring($ts; 12; 2))
	$mi:=Num(Substring($ts; 15; 2))
	$s:=Num(Substring($ts; 18; 2))
	$msI:=Num(Substring($ts; 21; 3))
	
	$ms:=This.__computeEpochMs($y; $mo; $d; $h; $mi; $s; $msI)
	return $ms
	
	// Internal helper: build epochMs from UTC fields
Function __computeEpochMs(\
$y : Integer; \
$mo : Integer; \
$d : Integer; \
$h : Integer; \
$mi : Integer; \
$s : Integer; \
$msI : Integer\
)->$ms : Real
	
	// 1) days since Unix epoch
	var $baseDate : Date
	var $thisDate : Date
	var $days : Integer
	
	$ms:=0  // Default value if date parsing fails
	
	$baseDate:=!1970-01-01!
	// Use 4D’s Date parser. Ensure regional settings don't break "MM/DD/YYYY" assumption.
	// Using pad helper ensures MM and DD format.
	$thisDate:=Date(This.__pad($mo; 2)+"/"+This.__pad($d; 2)+"/"+This.__pad($y; 4))
	
	If ($thisDate#!00-00-00!)  // Proceed only if date parsing was successful
		$days:=$thisDate-$baseDate
		
		// 2) seconds since midnight UTC
		var $secTot : Integer
		$secTot:=($h*3600)+($mi*60)+$s
		
		// 3) combine
		var $msPerDay; $msPerSecond : Real
		$msPerDay:=Num(86400000)
		$msPerSecond:=Num(1000)
		$ms:=Num($days*$msPerDay)+Num($secTot*$msPerSecond)+Num($msI)
	End if 
	return $ms
	
	
	// Decompose epochMs into UTC fields
Function __splitEpoch() : Object
	var $baseDate : Date
	var $days : Integer
	var $remMs : Real
	var $secTot : Integer
	var $h; $mi; $s : Integer
	var $dDate : Date
	var $y; $mo; $dDay : Integer
	var $msI : Integer
	
	var $msPerDay; $msPerSecond : Real
	$msPerDay:=Num(86400000)
	$msPerSecond:=Num(1000)
	
	$baseDate:=!1970-01-01!
	$days:=Int(This.epochMs/$msPerDay)
	$remMs:=This.epochMs-($days*$msPerDay)
	If ($remMs<0)
		$remMs:=$msPerDay+$remMs
		$days:=$days-1
	End if 
	
	$secTot:=Int($remMs/$msPerSecond)
	$msI:=Round($remMs-($secTot*$msPerSecond); 0)
	
	$h:=Int($secTot/3600)
	$mi:=Int(($secTot-($h*3600))/60)
	$s:=$secTot-($h*3600)-($mi*60)
	
	// Compute UTC date using 4D's date math
	$dDate:=Add to date($baseDate; 0; 0; $days)
	$y:=Year of($dDate)
	$mo:=Month of($dDate)
	$dDay:=Day of($dDate)
	
	// Create the result object
	return {\
		year: $y; \
		month: $mo; \
		day: $dDay; \
		hours: $h; \
		minutes: $mi; \
		seconds: $s; \
		millisecond: $msI\
		}
	
	
	// zero‑pad helper
Function __pad($num : Integer; $len : Integer)->$txt : Text
	var $s : Text
	$s:=String($num)
	While (Length($s)<$len)
		$s:="0"+$s
	End while 
	$txt:=$s
	return $txt
	
	//-----------------------------------------------------------------------------
	//  getters 
	//-----------------------------------------------------------------------------
Function get year()->$y : Integer
	$y:=This.__splitEpoch().year
	return $y
	
Function get month()->$m : Integer
	$m:=This.__splitEpoch().month
	return $m
	
Function get day()->$d : Integer
	$d:=This.__splitEpoch().day
	return $d
	
Function get hours()->$h : Integer
	$h:=This.__splitEpoch().hours
	return $h
	
Function get minutes()->$min : Integer
	$min:=This.__splitEpoch().minutes
	return $min
	
Function get seconds()->$s : Integer
	$s:=This.__splitEpoch().seconds
	return $s
	
Function get millisecond()->$ms : Integer
	$ms:=This.__splitEpoch().millisecond
	return $ms
	
Function get dayNumber() : Integer
	// Returns result of Day number for the current DateTime (local time)
	return Day number(This.toLocalDate())
	
Function get dayOf() : Integer
	// Returns result of Day of for the current DateTime (local time)
	return Day of(This.toLocalDate())
	
	//-----------------------------------------------------------------------------
	//  ISO formatting (always UTC) 
	//-----------------------------------------------------------------------------
Function toISODate()->$txt : Text
	var $p : Object
	$p:=This.__splitEpoch()
	$txt:=This.__pad($p.year; 4)+"-"+This.__pad($p.month; 2)+"-"+This.__pad($p.day; 2)
	return $txt
	
Function toISOTime()->$txt : Text
	var $p : Object
	$p:=This.__splitEpoch()
	$txt:=This.__pad($p.hours; 2)+":"+This.__pad($p.minutes; 2)\
		+":"+This.__pad($p.seconds; 2)+"."\
		+This.__pad($p.millisecond; 3)
	return $txt
	
Function toISOString()->$txt : Text
	$txt:=This.toISODate()+"T"+This.toISOTime()+"Z"
	return $txt
	
	//-----------------------------------------------------------------------------
	//  Conversion to Local 4D Types
	//-----------------------------------------------------------------------------
Function toLocalDate()->$localDate : Date
	var $utcIsoString : Text
	$utcIsoString:=This.toISOString()
	// 4D's Date() function automatically converts from UTC ('Z') to local
	$localDate:=Date($utcIsoString)
	return $localDate
	
Function toLocalTime()->$localTime : Time
	var $utcIsoString : Text
	$utcIsoString:=This.toISOString()
	// 4D's Time() function automatically converts from UTC ('Z') to local
	$localTime:=Time($utcIsoString)
	return $localTime
	
Function toEpochMs()->$ms : Real
	$ms:=This.epochMs
	return $ms
	
Function toEpochSeconds()->$s : Integer
	$s:=Int(This.epochMs/1000)
	return $s
	
	//-----------------------------------------------------------------------------
	//  plus / minus 
	//-----------------------------------------------------------------------------
Function plusMilliseconds($n : Real) : cs.DateTime
	var $e : Real
	$e:=This.epochMs+$n
	return This.fromEpochMilliseconds($e)
	
Function plusSeconds($n : Integer) : cs.DateTime
	return This.plusMilliseconds($n*1000)
	
Function plusMinutes($n : Integer) : cs.DateTime
	return This.plusMilliseconds($n*60000)
	
Function plusHours($n : Integer) : cs.DateTime
	return This.plusMilliseconds($n*3600000)
	
Function plusDays($n : Integer)->$newDt : cs.DateTime
	return This.plusMilliseconds($n*86400000)
	
Function plusDuration($duration : cs.Duration)->$newDt : cs.DateTime
	If ($duration=Null)
		// Adding null duration changes nothing
		$newDt:=This.fromEpochMilliseconds(This.epochMs)
	Else 
		$newDt:=This.plusMilliseconds($duration.totalMilliseconds)
	End if 
	return $newDt
	
Function minus($other : cs.DateTime)->$dur : cs.Duration
	var $delta : Real
	If ($other=Null)
		// Treat as error? Returning cs.Duration.new(This.epochMs) for now
		$delta:=This.epochMs
	Else 
		$delta:=This.epochMs-$other.epochMs
	End if 
	
	$dur:=cs.Duration.new().fromMilliseconds($delta)
	return $dur
	
Function minusDuration($duration : cs.Duration)->$newDt : cs.DateTime
	If ($duration=Null)
		// Subtracting null duration changes nothing
		$newDt:=This.fromEpochMilliseconds(This.epochMs)
	Else 
		// Subtracting is adding the negative
		$newDt:=This.plusMilliseconds(-$duration.totalMilliseconds)
	End if 
	
	return $newDt
	
	//-----------------------------------------------------------------------------
	//  comparison
	//-----------------------------------------------------------------------------
Function compareTo($other : cs.DateTime)->$delta : Real
	If ($other#Null)
		// difference in milliseconds
		$delta:=This.epochMs-$other.epochMs
	Else 
		// Consistent: this > null
		$delta:=1
	End if 
	
	return $delta
	
Function equals($other : cs.DateTime) : Boolean
	If ($other#Null)
		return (This.epochMs=$other.epochMs)
	End if 
	
	return False
	
Function isBefore($other : cs.DateTime) : Boolean
	var $isBefore : Boolean  // Defaults to False
	// Only true if other is not null AND comparison is negative
	$isBefore:=(($other#Null) && (This.compareTo($other)<0))
	return $isBefore
	
Function isAfter($other : cs.DateTime) : Boolean
	var $isAfter : Boolean  // Defaults to False
	// Only true if other is not null AND comparison is positive
	$isAfter:=(($other#Null) && (This.compareTo($other)>0))
	return $isAfter
	