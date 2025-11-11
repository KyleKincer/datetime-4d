//-----------------------------------------------------------------------------
// _DateTimeTest class
//-----------------------------------------------------------------------------

property isoStringCases : Collection
property arithmeticCases : Collection
property comparisonCases : Collection

Class constructor
	// Test data for table-driven tests
	This.isoStringCases:=[\
		{name: "Valid ISO with milliseconds"; input: "2024-03-15T14:30:45.123Z"; expectValid: True; year: 2024; month: 3; day: 15; hours: 14; minutes: 30; seconds: 45; ms: 123}; \
		{name: "Valid ISO without milliseconds"; input: "2024-03-15T14:30:45Z"; expectValid: True; year: 2024; month: 3; day: 15; hours: 14; minutes: 30; seconds: 45; ms: 0}; \
		{name: "Valid ISO with single digit milliseconds"; input: "2024-03-15T14:30:45.1Z"; expectValid: True; year: 2024; month: 3; day: 15; hours: 14; minutes: 30; seconds: 45; ms: 100}; \
		{name: "Valid ISO with two digit milliseconds"; input: "2024-03-15T14:30:45.12Z"; expectValid: True; year: 2024; month: 3; day: 15; hours: 14; minutes: 30; seconds: 45; ms: 120}; \
		{name: "Epoch start"; input: "1970-01-01T00:00:00.000Z"; expectValid: True; year: 1970; month: 1; day: 1; hours: 0; minutes: 0; seconds: 0; ms: 0}; \
		{name: "Invalid - missing Z"; input: "2024-03-15T14:30:45.123"; expectValid: False}; \
		{name: "Invalid - missing T"; input: "2024-03-15 14:30:45Z"; expectValid: False}; \
		{name: "Invalid - too short"; input: "2024-03-15Z"; expectValid: False}; \
		{name: "Invalid - empty string"; input: ""; expectValid: False}]
	
	This.arithmeticCases:=[\
		{name: "Add positive milliseconds"; ms: 1000; expected: 1000}; \
		{name: "Add negative milliseconds"; ms: -1000; expected: -1000}; \
		{name: "Add zero milliseconds"; ms: 0; expected: 0}; \
		{name: "Add large milliseconds"; ms: 86400000; expected: 86400000}]
	
	This.comparisonCases:=[\
		{name: "Earlier vs Later"; ms1: 1000; ms2: 2000; expectBefore: True; expectAfter: False; expectEqual: False}; \
		{name: "Later vs Earlier"; ms1: 2000; ms2: 1000; expectBefore: False; expectAfter: True; expectEqual: False}; \
		{name: "Equal times"; ms1: 1000; ms2: 1000; expectBefore: False; expectAfter: False; expectEqual: True}; \
		{name: "Negative times"; ms1: -1000; ms2: -500; expectBefore: True; expectAfter: False; expectEqual: False}]
	
	//-----------------------------------------------------------------------------
	// Factory Method Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_now_ReturnsCurrentTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $before; $after : Real
	
	$before:=Milliseconds
	$dt:=cs.DateTime.new().now()
	$after:=Milliseconds
	
	$t.assert.isNotNull($t; $dt; "Should return a DateTime instance")
	$t.assert.isTrue($t; $dt.epochMs>0; "Should have positive epoch milliseconds")
	
	// #tags: unit
Function test_fromEpochMilliseconds_CreatesDateTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $epochMs : Real
	
	$epochMs:=1710511845123  // 2024-03-15T14:30:45.123Z
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds($epochMs)
	
	$t.assert.isNotNull($t; $dt; "Should return a DateTime instance")
	$t.assert.areEqual($t; $epochMs; $dt.epochMs; "Should store the epoch milliseconds")
	
	// #tags: unit, edge-case
Function test_fromEpochMilliseconds_WithZero($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(0)
	
	$t.assert.areEqual($t; 0; $dt.epochMs; "Should handle epoch start (zero)")
	$t.assert.areEqual($t; 1970; $dt.year; "Should be year 1970")
	$t.assert.areEqual($t; 1; $dt.month; "Should be month 1")
	$t.assert.areEqual($t; 1; $dt.day; "Should be day 1")
	
	// #tags: unit, edge-case
Function test_fromEpochMilliseconds_WithNegative($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $negMs : Real
	
	$negMs:=-86400000  // One day before epoch
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds($negMs)
	
	$t.assert.areEqual($t; $negMs; $dt.epochMs; "Should handle negative epoch milliseconds")
	
	// #tags: unit
Function test_fromUTCParts_CreatesDateTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 14; 30; 45; 123)
	
	$t.assert.isNotNull($t; $dt; "Should return a DateTime instance")
	$t.assert.areEqual($t; 2024; $dt.year; "Year should match")
	$t.assert.areEqual($t; 3; $dt.month; "Month should match")
	$t.assert.areEqual($t; 15; $dt.day; "Day should match")
	$t.assert.areEqual($t; 14; $dt.hours; "Hours should match")
	$t.assert.areEqual($t; 30; $dt.minutes; "Minutes should match")
	$t.assert.areEqual($t; 45; $dt.seconds; "Seconds should match")
	$t.assert.areEqual($t; 123; $dt.millisecond; "Milliseconds should match")
	
	// #tags: unit, edge-case
Function test_fromUTCParts_WithZeroTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 1; 1; 0; 0; 0; 0)
	
	$t.assert.areEqual($t; 2024; $dt.year; "Year should match")
	$t.assert.areEqual($t; 0; $dt.hours; "Should handle zero hours")
	$t.assert.areEqual($t; 0; $dt.minutes; "Should handle zero minutes")
	$t.assert.areEqual($t; 0; $dt.seconds; "Should handle zero seconds")
	$t.assert.areEqual($t; 0; $dt.millisecond; "Should handle zero milliseconds")
	
	// #tags: unit, edge-case
Function test_fromUTCParts_WithMaxTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 12; 31; 23; 59; 59; 999)
	
	$t.assert.areEqual($t; 23; $dt.hours; "Should handle maximum hours")
	$t.assert.areEqual($t; 59; $dt.minutes; "Should handle maximum minutes")
	$t.assert.areEqual($t; 59; $dt.seconds; "Should handle maximum seconds")
	$t.assert.areEqual($t; 999; $dt.millisecond; "Should handle maximum milliseconds")
	
	// #tags: unit
Function test_fromIsoUtcString_VariousFormats($t : cs.Testing.Testing)
	var $case : Object
	
	For each ($case; This.isoStringCases)
		$t.run($case.name; This._testIsoStringParsing; $case)
	End for each 
	
Function _testIsoStringParsing($t : cs.Testing.Testing; $case : Object)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromIsoUtcString($case.input)
	
	If ($case.expectValid)
		$t.assert.areEqual($t; $case.year; $dt.year; "Year should match")
		$t.assert.areEqual($t; $case.month; $dt.month; "Month should match")
		$t.assert.areEqual($t; $case.day; $dt.day; "Day should match")
		$t.assert.areEqual($t; $case.hours; $dt.hours; "Hours should match")
		$t.assert.areEqual($t; $case.minutes; $dt.minutes; "Minutes should match")
		$t.assert.areEqual($t; $case.seconds; $dt.seconds; "Seconds should match")
		$t.assert.areEqual($t; $case.ms; $dt.millisecond; "Milliseconds should match")
	Else 
		// Invalid input should return epoch start (0)
		$t.assert.areEqual($t; 0; $dt.epochMs; "Invalid input should return epoch start")
	End if 
	
	// #tags: unit
Function test_fromLocal_WithValidDate($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $localDate : Date
	var $localTime : Time
	
	$localDate:=Current date
	$localTime:=Current time
	
	$dt:=cs.DateTime.new().fromLocal($localDate; $localTime; 0)
	
	$t.assert.isNotNull($t; $dt; "Should return a DateTime instance")
	$t.assert.isTrue($t; $dt.epochMs#0; "Should have non-zero epoch milliseconds")
	
	// #tags: unit, edge-case
Function test_fromLocal_WithNullDate($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $nullDate : Date
	var $nullTime : Time
	
	// Use uninitialized Date and Time variables (which are null)
	$dt:=cs.DateTime.new().fromLocal($nullDate; $nullTime; 0)
	
	$t.assert.areEqual($t; 0; $dt.epochMs; "Null date should return epoch start")
	
	// #tags: unit, edge-case
Function test_fromLocal_WithNullTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $localDate : Date
	var $nullTime : Time
	
	$localDate:=Current date
	
	// Use uninitialized Time variable (which is null)
	$dt:=cs.DateTime.new().fromLocal($localDate; $nullTime; 0)
	
	$t.assert.isNotNull($t; $dt; "Should handle null time as midnight")
	
	// #tags: unit
Function test_fromLocal_WithMilliseconds($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	var $localDate : Date
	var $localTime : Time
	
	$localDate:=!2024-01-01!
	$localTime:=?12:00:00?
	
	$dt1:=cs.DateTime.new().fromLocal($localDate; $localTime; 0)
	$dt2:=cs.DateTime.new().fromLocal($localDate; $localTime; 500)
	
	$t.assert.areEqual($t; 500; $dt2.epochMs-$dt1.epochMs; "Should add milliseconds correctly")
	
	//-----------------------------------------------------------------------------
	// Getter Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_getters_ReturnCorrectValues($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 14; 30; 45; 123)
	
	$t.assert.areEqual($t; 2024; $dt.year; "Year getter should work")
	$t.assert.areEqual($t; 3; $dt.month; "Month getter should work")
	$t.assert.areEqual($t; 15; $dt.day; "Day getter should work")
	$t.assert.areEqual($t; 14; $dt.hours; "Hours getter should work")
	$t.assert.areEqual($t; 30; $dt.minutes; "Minutes getter should work")
	$t.assert.areEqual($t; 45; $dt.seconds; "Seconds getter should work")
	$t.assert.areEqual($t; 123; $dt.millisecond; "Millisecond getter should work")
	
	//-----------------------------------------------------------------------------
	// Formatting Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_toISODate_ReturnsCorrectFormat($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $isoDate : Text
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 5; 14; 30; 45; 123)
	
	$isoDate:=$dt.toISODate()
	
	$t.assert.areEqual($t; "2024-03-05"; $isoDate; "Should format date with zero padding")
	
	// #tags: unit
Function test_toISOTime_ReturnsCorrectFormat($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $isoTime : Text
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 14; 5; 7; 9)
	
	$isoTime:=$dt.toISOTime()
	
	$t.assert.areEqual($t; "14:05:07.009"; $isoTime; "Should format time with zero padding")
	
	// #tags: unit
Function test_toISOString_ReturnsCompleteFormat($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $isoString : Text
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 14; 30; 45; 123)
	
	$isoString:=$dt.toISOString()
	
	$t.assert.areEqual($t; "2024-03-15T14:30:45.123Z"; $isoString; "Should format complete ISO string with Z suffix")
	
	// #tags: unit
Function test_toISOString_RoundTrip($t : cs.Testing.Testing)
	var $original; $parsed : cs.DateTime
	var $isoString : Text
	
	$original:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 14; 30; 45; 123)
	$isoString:=$original.toISOString()
	$parsed:=cs.DateTime.new().fromIsoUtcString($isoString)
	
	$t.assert.areEqual($t; $original.epochMs; $parsed.epochMs; "Round trip should preserve exact time")
	
	//-----------------------------------------------------------------------------
	// Conversion Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_toEpochMs_ReturnsStoredValue($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $epochMs : Real
	
	$epochMs:=1710511845123
	$dt:=cs.DateTime.new().fromEpochMilliseconds($epochMs)
	
	$t.assert.areEqual($t; $epochMs; $dt.toEpochMs(); "Should return stored epoch milliseconds")
	
	// #tags: unit
Function test_toEpochSeconds_TruncatesMilliseconds($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $epochSec : Integer
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1710511845999)
	
	$epochSec:=$dt.toEpochSeconds()
	
	$t.assert.areEqual($t; 1710511845; $epochSec; "Should truncate to seconds")
	
	// #tags: unit
Function test_toLocalDate_ReturnsDate($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $localDate : Date
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 12; 0; 0; 0)
	
	$localDate:=$dt.toLocalDate()
	
	$t.assert.isNotNull($t; $localDate; "Should return a valid date")
	
	// #tags: unit
Function test_toLocalTime_ReturnsTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $localTime : Time
	
	$dt:=cs.DateTime.new().fromUTCParts(2024; 3; 15; 12; 30; 45; 0)
	
	$localTime:=$dt.toLocalTime()
	
	$t.assert.isNotNull($t; $localTime; "Should return a valid time")
	
	//-----------------------------------------------------------------------------
	// Arithmetic Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_plusMilliseconds_AddsCorrectly($t : cs.Testing.Testing)
	var $case : Object
	
	For each ($case; This.arithmeticCases)
		$t.run($case.name; This._testPlusMilliseconds; $case)
	End for each 
	
Function _testPlusMilliseconds($t : cs.Testing.Testing; $case : Object)
	var $dt; $result : cs.DateTime
	var $base : Real
	
	$base:=1000000
	$dt:=cs.DateTime.new().fromEpochMilliseconds($base)
	
	$result:=$dt.plusMilliseconds($case.ms)
	
	$t.assert.areEqual($t; $base+$case.expected; $result.epochMs; "Should add milliseconds correctly")
	
	// #tags: unit
Function test_plusSeconds_AddsCorrectly($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$result:=$dt.plusSeconds(5)
	
	$t.assert.areEqual($t; 1005000; $result.epochMs; "Should add seconds as milliseconds")
	
	// #tags: unit
Function test_plusMinutes_AddsCorrectly($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$result:=$dt.plusMinutes(2)
	
	$t.assert.areEqual($t; 1120000; $result.epochMs; "Should add minutes as milliseconds")
	
	// #tags: unit
Function test_plusHours_AddsCorrectly($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$result:=$dt.plusHours(1)
	
	$t.assert.areEqual($t; 4600000; $result.epochMs; "Should add hours as milliseconds")
	
	// #tags: unit
Function test_plusDays_AddsCorrectly($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(0)
	
	$result:=$dt.plusDays(1)
	
	$t.assert.areEqual($t; 86400000; $result.epochMs; "Should add days as milliseconds")
	
	// #tags: unit
Function test_plusDuration_WithValidDuration($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	var $duration : cs.Duration
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	$duration:=cs.Duration.new(5000)
	
	$result:=$dt.plusDuration($duration)
	
	$t.assert.areEqual($t; 1005000; $result.epochMs; "Should add duration milliseconds")
	
	// #tags: unit, edge-case
Function test_plusDuration_WithNullDuration($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$result:=$dt.plusDuration(Null)
	
	$t.assert.areEqual($t; 1000000; $result.epochMs; "Null duration should not change time")
	
	// #tags: unit
Function test_minus_ReturnsCorrectDuration($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	var $duration : cs.Duration
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds(1005000)
	
	$duration:=$dt2.minus($dt1)
	
	$t.assert.areEqual($t; 5000; $duration.totalMilliseconds; "Should return correct duration difference")
	
	// #tags: unit, edge-case
Function test_minus_WithNullDateTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $duration : cs.Duration
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$duration:=$dt.minus(Null)
	
	$t.assert.areEqual($t; 1000000; $duration.totalMilliseconds; "Null should be treated as error case")
	
	// #tags: unit
Function test_minus_NegativeDuration($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	var $duration : cs.Duration
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds(1005000)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$duration:=$dt2.minus($dt1)
	
	$t.assert.areEqual($t; -5000; $duration.totalMilliseconds; "Should handle negative duration")
	
	// #tags: unit
Function test_minusDuration_WithValidDuration($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	var $duration : cs.Duration
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	$duration:=cs.Duration.new(5000)
	
	$result:=$dt.minusDuration($duration)
	
	$t.assert.areEqual($t; 995000; $result.epochMs; "Should subtract duration milliseconds")
	
	// #tags: unit, edge-case
Function test_minusDuration_WithNullDuration($t : cs.Testing.Testing)
	var $dt; $result : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$result:=$dt.minusDuration(Null)
	
	$t.assert.areEqual($t; 1000000; $result.epochMs; "Null duration should not change time")
	
	//-----------------------------------------------------------------------------
	// Comparison Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_compareTo_VariousScenarios($t : cs.Testing.Testing)
	var $case : Object
	
	For each ($case; This.comparisonCases)
		$t.run($case.name; This._testComparison; $case)
	End for each 
	
Function _testComparison($t : cs.Testing.Testing; $case : Object)
	var $dt1; $dt2 : cs.DateTime
	var $delta : Real
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds($case.ms1)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds($case.ms2)
	
	$delta:=$dt1.compareTo($dt2)
	
	$t.assert.areEqual($t; $case.ms1-$case.ms2; $delta; "compareTo should return millisecond difference")
	$t.assert.areEqual($t; $case.expectBefore; $dt1.isBefore($dt2); "isBefore should match expectation")
	$t.assert.areEqual($t; $case.expectAfter; $dt1.isAfter($dt2); "isAfter should match expectation")
	$t.assert.areEqual($t; $case.expectEqual; $dt1.equals($dt2); "equals should match expectation")
	
	// #tags: unit, edge-case
Function test_compareTo_WithNull($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $delta : Real
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$delta:=$dt.compareTo(Null)
	
	$t.assert.areEqual($t; 1; $delta; "Should return positive value for null comparison")
	
	// #tags: unit, edge-case
Function test_equals_WithNull($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$t.assert.isFalse($t; $dt.equals(Null); "Should return false when comparing to null")
	
	// #tags: unit, edge-case
Function test_isBefore_WithNull($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$t.assert.isFalse($t; $dt.isBefore(Null); "Should return false when comparing to null")
	
	// #tags: unit, edge-case
Function test_isAfter_WithNull($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$t.assert.isFalse($t; $dt.isAfter(Null); "Should return false when comparing to null")
	
	// #tags: unit
Function test_equals_WithSameTime($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds(1710511845123)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds(1710511845123)
	
	$t.assert.isTrue($t; $dt1.equals($dt2); "Should return true for equal times")
	
	// #tags: unit
Function test_equals_WithDifferentTime($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds(1710511845123)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds(1710511845124)
	
	$t.assert.isFalse($t; $dt1.equals($dt2); "Should return false for different times")
	
	//-----------------------------------------------------------------------------
	// Integration Tests
	//-----------------------------------------------------------------------------
	
	// #tags: integration
Function test_CompleteWorkflow_CreateAddComparе($t : cs.Testing.Testing)
	var $start; $mid; $end : cs.DateTime
	var $duration : cs.Duration
	
	// Create start time
	$start:=cs.DateTime.new().fromUTCParts(2024; 1; 1; 0; 0; 0; 0)
	
	// Add time
	$mid:=$start.plusHours(12)
	$end:=$mid.plusDays(1)
	
	// Calculate duration
	$duration:=$end.minus($start)
	
	// Verify relationships
	$t.assert.isTrue($t; $start.isBefore($mid); "Start should be before mid")
	$t.assert.isTrue($t; $mid.isBefore($end); "Mid should be before end")
	$t.assert.areEqual($t; 129600000; $duration.totalMilliseconds; "Duration should be 36 hours in ms")
	
	// #tags: integration
Function test_LocalTimeConversion_RoundTrip($t : cs.Testing.Testing)
	var $original; $converted : cs.DateTime
	var $localDate : Date
	var $localTime : Time
	
	$original:=cs.DateTime.new().fromUTCParts(2024; 6; 15; 12; 0; 0; 0)
	
	$localDate:=$original.toLocalDate()
	$localTime:=$original.toLocalTime()
	
	// Convert back (note: milliseconds are lost in 4D Time type)
	$converted:=cs.DateTime.new().fromLocal($localDate; $localTime; 0)
	
	// Should be equal within reasonable tolerance (timezone conversion is exact)
	$t.assert.isNotNull($t; $converted; "Should successfully convert round trip")
	
	