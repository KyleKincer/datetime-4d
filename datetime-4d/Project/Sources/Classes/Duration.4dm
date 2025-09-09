//-----------------------------------------------------------------------------
// cs.Duration class
//-----------------------------------------------------------------------------
property _days : Integer  // Whole days component
property _hours : Integer  // Whole hours component (0-23)
property _minutes : Integer  // Whole minutes component (0-59)
property _seconds : Integer  // Whole seconds component (0-59)
property _millisecond : Integer  // Millisecond component (0-999)
property totalMilliseconds : Real  // The total duration in ms (can be negative)

Class constructor($deltaMs : Variant)
	// Constructor initializes based on total milliseconds
	var $msValue : Real
	Case of 
		: (Count parameters=0)
			// Default: Zero duration
			$msValue:=0
		: ((Value type($deltaMs)=Is real) | (Value type($deltaMs)=Is longint))
			$msValue:=$deltaMs
			
	End case 
	
	var $split : Object
	$split:=This.__splitDuration($msValue)
	
	This._days:=$split.days
	This._hours:=$split.hours
	This._minutes:=$split.minutes
	This._seconds:=$split.seconds
	This._millisecond:=$split.milliseconds
	This.totalMilliseconds:=$split.duration  // Use the potentially signed duration from split
	
	
	//-----------------------------------------------------------------------------
	//  Instance Factory Methods
	//-----------------------------------------------------------------------------
	
	// Creates a Duration from a total number of milliseconds
Function fromMilliseconds($ms : Real)->$dur : cs.Duration
	$dur:=cs.Duration.new($ms)  // Call constructor directly
	
	// Creates a Duration representing the time between two DateTime instances
Function between($startInclusive : cs.DateTime; $endExclusive : cs.DateTime)->$dur : cs.Duration
	var $deltaMs : Real
	If (($startInclusive#Null) & ($endExclusive#Null))
		// Use DateTime's compareTo which returns the difference in ms
		$deltaMs:=$endExclusive.compareTo($startInclusive)
	End if 
	
	$dur:=cs.Duration.new($deltaMs)  // Call constructor with calculated ms
	
	// Creates a Duration of the specified number of days (can be fractional)
Function ofDays($numDays : Real)->$dur : cs.Duration
	var $ms : Real
	$ms:=$numDays*86400000  // Use float for multiplication
	$dur:=This.fromMilliseconds($ms)
	return $dur
	
	// Creates a Duration of the specified number of hours (can be fractional)
Function ofHours($numHours : Real)->$dur : cs.Duration
	var $ms : Real
	$ms:=$numHours*3600000  // Use float for multiplication
	$dur:=This.fromMilliseconds($ms)
	return $dur
	
	// Creates a Duration of the specified number of minutes (can be fractional)
Function ofMinutes($numMinutes : Real)->$dur : cs.Duration
	var $ms : Real
	$ms:=$numMinutes*60000  // Use float for multiplication
	$dur:=This.fromMilliseconds($ms)
	return $dur
	
	// Creates a Duration of the specified number of seconds (can be fractional)
Function ofSeconds($numSeconds : Real)->$dur : cs.Duration
	var $ms : Real
	$ms:=$numSeconds*1000  // Use float for multiplication
	$dur:=This.fromMilliseconds($ms)
	return $dur
	
	// Creates a Duration of the specified number of ticks (can be fractional)
Function ofTicks($numTicks : Real)->$dur : cs.Duration
	var $ms : Real
	$ms:=$numTicks*(50/3)
	$dur:=This.fromMilliseconds($ms)
	return $dur
	
Function __splitDuration($duration : Real)->$split : Object
	var $neg : Boolean
	var $absDuration : Real
	$split:={}
	
	$neg:=($duration<0)
	$absDuration:=Abs($duration)
	
	// Store the original signed duration first
	$split.duration:=$duration
	
	// Calculate components based on absolute duration
	$split.days:=Int($absDuration/86400000)
	$absDuration:=$absDuration-($split.days*86400000)
	$split.hours:=Int($absDuration/3600000)
	$absDuration:=$absDuration-($split.hours*3600000)
	$split.minutes:=Int($absDuration/60000)
	$absDuration:=$absDuration-($split.minutes*60000)
	$split.seconds:=Int($absDuration/1000)
	$absDuration:=$absDuration-($split.seconds*1000)
	$split.milliseconds:=Round($absDuration; 0)  // Round remaining ms
	return $split
	
	
	//-----------------------------------------------------------------------------
	//  Total Value Getters 
	//-----------------------------------------------------------------------------
Function get ticks()->$val : Real
	$val:=This.totalMilliseconds*(3/50)
	
Function get seconds()->$val : Real
	$val:=This.totalMilliseconds/1000
	
Function get minutes()->$val : Real
	$val:=This.totalMilliseconds/60000
	
Function get hours()->$val : Real
	$val:=This.totalMilliseconds/3600000
	
Function get days()->$val : Real
	$val:=This.totalMilliseconds/86400000
	
	//-----------------------------------------------------------------------------
	//  Absolute Value
	//-----------------------------------------------------------------------------
Function abs()->$newDur : cs.Duration
	// Use factory method on a new instance
	$newDur:=cs.Duration.new().fromMilliseconds(Abs(This.totalMilliseconds))
	
	//-----------------------------------------------------------------------------
	//  String Representation
	//-----------------------------------------------------------------------------
Function toString()->$txt : Text
	var $negative : Boolean
	var $absDays : Integer
	var $absHours : Integer
	var $absMinutes : Integer
	var $absSeconds : Integer
	var $absMs : Integer
	var $pieces : Collection
	var $seg : Text
	var $count : Integer
	
	$negative:=(This.totalMilliseconds<0)
	
	// Use absolute values of components for display parts
	$absDays:=Abs(This._days)
	$absHours:=Abs(This._hours)
	$absMinutes:=Abs(This._minutes)
	$absSeconds:=Abs(This._seconds)
	$absMs:=Abs(This._millisecond)
	
	$pieces:=[]
	
	If ($absDays#0)
		$seg:=String($absDays)+" day"+($absDays>1 ? "s" : "")
		$pieces.push($seg)
	End if 
	If ($absHours#0)
		$seg:=String($absHours)+" hour"+($absHours>1 ? "s" : "")
		$pieces.push($seg)
	End if 
	If ($absMinutes#0)
		$seg:=String($absMinutes)+" minute"+($absMinutes>1 ? "s" : "")
		$pieces.push($seg)
	End if 
	If ($absSeconds#0)
		$seg:=String($absSeconds)+" second"+($absSeconds>1 ? "s" : "")
		$pieces.push($seg)
	End if 
	$count:=$pieces.length
	If (($absMs#0) || ($count=0))
		$seg:=String($absMs)+" ms"  // Show non-negative ms part
		$pieces.push($seg)
	End if 
	
	$txt:=""
	For each ($seg; $pieces)
		If (Length($txt)>0)
			$txt:=$txt+", "
		End if 
		$txt:=$txt+$seg
	End for each 
	
	If ($negative)
		$txt:="-"+$txt
	End if 
	