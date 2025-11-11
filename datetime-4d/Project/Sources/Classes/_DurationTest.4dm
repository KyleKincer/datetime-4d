//-----------------------------------------------------------------------------
// _DurationTest class
//-----------------------------------------------------------------------------

property constructorCases : Collection
property conversionCases : Collection
property ofMethodsCases : Collection

Class constructor
	// Test data for table-driven tests
	This.constructorCases:=[\
		{name: "Positive milliseconds"; input: 5000; expectedMs: 5000}; \
		{name: "Negative milliseconds"; input: -5000; expectedMs: -5000}; \
		{name: "Zero milliseconds"; input: 0; expectedMs: 0}; \
		{name: "Large positive value"; input: 86400000; expectedMs: 86400000}; \
		{name: "Large negative value"; input: -86400000; expectedMs: -86400000}]
	
	This.conversionCases:=[\
		{name: "5 seconds"; ms: 5000; ticks: 300; seconds: 5; minutes: 0.083333; hours: 0.001389; days: 0.000058}; \
		{name: "1 minute"; ms: 60000; ticks: 3600; seconds: 60; minutes: 1; hours: 0.016667; days: 0.000694}; \
		{name: "1 hour"; ms: 3600000; ticks: 216000; seconds: 3600; minutes: 60; hours: 1; days: 0.041667}; \
		{name: "1 day"; ms: 86400000; ticks: 5184000; seconds: 86400; minutes: 1440; hours: 24; days: 1}]
	
	This.ofMethodsCases:=[\
		{name: "ofDays(1)"; method: "ofDays"; input: 1; expectedMs: 86400000}; \
		{name: "ofDays(0.5)"; method: "ofDays"; input: 0.5; expectedMs: 43200000}; \
		{name: "ofHours(1)"; method: "ofHours"; input: 1; expectedMs: 3600000}; \
		{name: "ofHours(0.5)"; method: "ofHours"; input: 0.5; expectedMs: 1800000}; \
		{name: "ofMinutes(1)"; method: "ofMinutes"; input: 1; expectedMs: 60000}; \
		{name: "ofMinutes(0.5)"; method: "ofMinutes"; input: 0.5; expectedMs: 30000}; \
		{name: "ofSeconds(1)"; method: "ofSeconds"; input: 1; expectedMs: 1000}; \
		{name: "ofSeconds(0.5)"; method: "ofSeconds"; input: 0.5; expectedMs: 500}; \
		{name: "ofTicks(60)"; method: "ofTicks"; input: 60; expectedMs: 1000}]
	
	//-----------------------------------------------------------------------------
	// Constructor Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_constructor_WithNoParameters($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new()
	
	$t.assert.areEqual($t; 0; $duration.totalMilliseconds; "Default constructor should create zero duration")
	$t.assert.areEqual($t; 0; $duration._days; "Days component should be zero")
	$t.assert.areEqual($t; 0; $duration._hours; "Hours component should be zero")
	$t.assert.areEqual($t; 0; $duration._minutes; "Minutes component should be zero")
	$t.assert.areEqual($t; 0; $duration._seconds; "Seconds component should be zero")
	$t.assert.areEqual($t; 0; $duration._millisecond; "Milliseconds component should be zero")
	
	// #tags: unit
Function test_constructor_WithVariousInputs($t : cs.Testing.Testing)
	var $case : Object
	
	For each ($case; This.constructorCases)
		$t.run($case.name; This._testConstructor; $case)
	End for each 
	
Function _testConstructor($t : cs.Testing.Testing; $case : Object)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new($case.input)
	
	$t.assert.areEqual($t; $case.expectedMs; $duration.totalMilliseconds; "Total milliseconds should match input")
	
	// #tags: unit
Function test_constructor_ComponentsForOneDay($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new(86400000)  // 1 day
	
	$t.assert.areEqual($t; 1; $duration._days; "Should have 1 day")
	$t.assert.areEqual($t; 0; $duration._hours; "Should have 0 hours")
	$t.assert.areEqual($t; 0; $duration._minutes; "Should have 0 minutes")
	$t.assert.areEqual($t; 0; $duration._seconds; "Should have 0 seconds")
	$t.assert.areEqual($t; 0; $duration._millisecond; "Should have 0 milliseconds")
	
	// #tags: unit
Function test_constructor_ComponentsForComplexDuration($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $ms : Real
	
	// 1 day + 2 hours + 3 minutes + 4 seconds + 5 milliseconds
	$ms:=86400000+7200000+180000+4000+5
	
	$duration:=cs.Duration.new($ms)
	
	$t.assert.areEqual($t; 1; $duration._days; "Should have 1 day")
	$t.assert.areEqual($t; 2; $duration._hours; "Should have 2 hours")
	$t.assert.areEqual($t; 3; $duration._minutes; "Should have 3 minutes")
	$t.assert.areEqual($t; 4; $duration._seconds; "Should have 4 seconds")
	$t.assert.areEqual($t; 5; $duration._millisecond; "Should have 5 milliseconds")
	
	//-----------------------------------------------------------------------------
	// Factory Method Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_fromMilliseconds_CreatesCorrectDuration($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new().fromMilliseconds(5000)
	
	$t.assert.areEqual($t; 5000; $duration.totalMilliseconds; "Should store milliseconds correctly")
	
	// #tags: unit, edge-case
Function test_fromMilliseconds_WithZero($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new().fromMilliseconds(0)
	
	$t.assert.areEqual($t; 0; $duration.totalMilliseconds; "Should handle zero milliseconds")
	
	// #tags: unit, edge-case
Function test_fromMilliseconds_WithNegative($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new().fromMilliseconds(-5000)
	
	$t.assert.areEqual($t; -5000; $duration.totalMilliseconds; "Should handle negative milliseconds")
	
	// #tags: unit
Function test_between_WithTwoDateTimes($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	var $duration : cs.Duration
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds(1005000)
	
	$duration:=cs.Duration.new().between($dt1; $dt2)
	
	$t.assert.areEqual($t; 5000; $duration.totalMilliseconds; "Should calculate duration between two DateTimes")
	
	// #tags: unit, edge-case
Function test_between_WithNullDateTimes($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new().between(Null; Null)
	
	$t.assert.areEqual($t; 0; $duration.totalMilliseconds; "Null DateTimes should result in zero duration")
	
	// #tags: unit, edge-case
Function test_between_WithOneNullDateTime($t : cs.Testing.Testing)
	var $dt : cs.DateTime
	var $duration : cs.Duration
	
	$dt:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$duration:=cs.Duration.new().between($dt; Null)
	
	$t.assert.areEqual($t; 0; $duration.totalMilliseconds; "One null DateTime should result in zero duration")
	
	// #tags: unit
Function test_between_NegativeDuration($t : cs.Testing.Testing)
	var $dt1; $dt2 : cs.DateTime
	var $duration : cs.Duration
	
	$dt1:=cs.DateTime.new().fromEpochMilliseconds(1005000)
	$dt2:=cs.DateTime.new().fromEpochMilliseconds(1000000)
	
	$duration:=cs.Duration.new().between($dt1; $dt2)
	
	$t.assert.areEqual($t; -5000; $duration.totalMilliseconds; "Should handle negative duration (end before start)")
	
	// #tags: unit
Function test_ofMethods_CreateCorrectDurations($t : cs.Testing.Testing)
	var $case : Object
	
	For each ($case; This.ofMethodsCases)
		$t.run($case.name; This._testOfMethod; $case)
	End for each 
	
Function _testOfMethod($t : cs.Testing.Testing; $case : Object)
	var $duration : cs.Duration
	var $factory : cs.Duration
	
	$factory:=cs.Duration.new()
	
	Case of 
		: ($case.method="ofDays")
			$duration:=$factory.ofDays($case.input)
		: ($case.method="ofHours")
			$duration:=$factory.ofHours($case.input)
		: ($case.method="ofMinutes")
			$duration:=$factory.ofMinutes($case.input)
		: ($case.method="ofSeconds")
			$duration:=$factory.ofSeconds($case.input)
		: ($case.method="ofTicks")
			$duration:=$factory.ofTicks($case.input)
	End case 
	
	$t.assert.areEqual($t; $case.expectedMs; $duration.totalMilliseconds; "Should convert to correct milliseconds")
	
	// #tags: unit, edge-case
Function test_ofDays_WithNegative($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new().ofDays(-1)
	
	$t.assert.areEqual($t; -86400000; $duration.totalMilliseconds; "Should handle negative days")
	
	// #tags: unit, edge-case
Function test_ofHours_WithNegative($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new().ofHours(-1)
	
	$t.assert.areEqual($t; -3600000; $duration.totalMilliseconds; "Should handle negative hours")
	
	// #tags: unit
Function test_ofTicks_Conversion($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	// 60 ticks = 1 second = 1000ms
	$duration:=cs.Duration.new().ofTicks(60)
	
	$t.assert.areEqual($t; 1000; $duration.totalMilliseconds; "Should convert ticks to milliseconds (60 ticks = 1000ms)")
	
	//-----------------------------------------------------------------------------
	// Getter Tests (Total Values)
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_totalValueGetters_VariousConversions($t : cs.Testing.Testing)
	var $case : Object
	
	For each ($case; This.conversionCases)
		$t.run($case.name; This._testConversions; $case)
	End for each 
	
Function _testConversions($t : cs.Testing.Testing; $case : Object)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new($case.ms)
	
	// Use approximate comparisons for floating point values (within 0.001 tolerance)
	$t.assert.isTrue($t; Abs($duration.ticks-$case.ticks)<1; "Ticks conversion should be correct")
	$t.assert.isTrue($t; Abs($duration.seconds-$case.seconds)<0.001; "Seconds conversion should be correct")
	$t.assert.isTrue($t; Abs($duration.minutes-$case.minutes)<0.001; "Minutes conversion should be correct")
	$t.assert.isTrue($t; Abs($duration.hours-$case.hours)<0.001; "Hours conversion should be correct")
	$t.assert.isTrue($t; Abs($duration.days-$case.days)<0.001; "Days conversion should be correct")
	
	// #tags: unit
Function test_ticks_Getter($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new(1000)  // 1 second = 60 ticks
	
	$t.assert.areEqual($t; 60; $duration.ticks; "1000ms should equal 60 ticks")
	
	// #tags: unit
Function test_seconds_Getter($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new(5000)
	
	$t.assert.areEqual($t; 5; $duration.seconds; "5000ms should equal 5 seconds")
	
	// #tags: unit
Function test_minutes_Getter($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new(120000)
	
	$t.assert.areEqual($t; 2; $duration.minutes; "120000ms should equal 2 minutes")
	
	// #tags: unit
Function test_hours_Getter($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new(7200000)
	
	$t.assert.areEqual($t; 2; $duration.hours; "7200000ms should equal 2 hours")
	
	// #tags: unit
Function test_days_Getter($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	$duration:=cs.Duration.new(172800000)
	
	$t.assert.areEqual($t; 2; $duration.days; "172800000ms should equal 2 days")
	
	//-----------------------------------------------------------------------------
	// Absolute Value Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_abs_WithPositiveDuration($t : cs.Testing.Testing)
	var $duration; $result : cs.Duration
	
	$duration:=cs.Duration.new(5000)
	
	$result:=$duration.abs()
	
	$t.assert.areEqual($t; 5000; $result.totalMilliseconds; "Absolute value of positive should remain positive")
	
	// #tags: unit
Function test_abs_WithNegativeDuration($t : cs.Testing.Testing)
	var $duration; $result : cs.Duration
	
	$duration:=cs.Duration.new(-5000)
	
	$result:=$duration.abs()
	
	$t.assert.areEqual($t; 5000; $result.totalMilliseconds; "Absolute value of negative should become positive")
	
	// #tags: unit, edge-case
Function test_abs_WithZeroDuration($t : cs.Testing.Testing)
	var $duration; $result : cs.Duration
	
	$duration:=cs.Duration.new(0)
	
	$result:=$duration.abs()
	
	$t.assert.areEqual($t; 0; $result.totalMilliseconds; "Absolute value of zero should remain zero")
	
	//-----------------------------------------------------------------------------
	// String Representation Tests
	//-----------------------------------------------------------------------------
	
	// #tags: unit
Function test_toString_WithZeroDuration($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	$duration:=cs.Duration.new(0)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "0 ms"; $str; "Zero duration should show as '0 ms'")
	
	// #tags: unit
Function test_toString_WithOnlyMilliseconds($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	$duration:=cs.Duration.new(500)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "500 ms"; $str; "Should show only milliseconds")
	
	// #tags: unit
Function test_toString_WithOnlySeconds($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	$duration:=cs.Duration.new(5000)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "5 seconds"; $str; "Should show seconds without ms")
	
	// #tags: unit
Function test_toString_WithSingularUnits($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	// 1 day + 1 hour + 1 minute + 1 second + 1 ms
	$duration:=cs.Duration.new(90061001)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "1 day, 1 hour, 1 minute, 1 second, 1 ms"; $str; "Should use singular forms")
	
	// #tags: unit
Function test_toString_WithPluralUnits($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	// 2 days + 2 hours + 2 minutes + 2 seconds + 2 ms
	$duration:=cs.Duration.new(180122002)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "2 days, 2 hours, 2 minutes, 2 seconds, 2 ms"; $str; "Should use plural forms")
	
	// #tags: unit
Function test_toString_WithNegativeDuration($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	$duration:=cs.Duration.new(-5000)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "-5 seconds"; $str; "Should show negative sign")
	
	// #tags: unit
Function test_toString_WithComplexNegativeDuration($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	// -1 day - 2 hours - 3 minutes
	$duration:=cs.Duration.new(-93780000)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "-1 day, 2 hours, 3 minutes"; $str; "Should show negative sign with components")
	
	// #tags: unit
Function test_toString_SkipsZeroComponents($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $str : Text
	
	// 1 day + 0 hours + 0 minutes + 5 seconds
	$duration:=cs.Duration.new(86405000)
	
	$str:=$duration.toString()
	
	$t.assert.areEqual($t; "1 day, 5 seconds"; $str; "Should skip zero components")
	
	//-----------------------------------------------------------------------------
	// Integration Tests
	//-----------------------------------------------------------------------------
	
	// #tags: integration
Function test_DurationWithDateTime_CompleteWorkflow($t : cs.Testing.Testing)
	var $dt1; $dt2; $dt3 : cs.DateTime
	var $duration1; $duration2; $totalDuration : cs.Duration
	
	// Create two DateTimes
	$dt1:=cs.DateTime.new().fromUTCParts(2024; 1; 1; 0; 0; 0; 0)
	$dt2:=cs.DateTime.new().fromUTCParts(2024; 1; 1; 12; 0; 0; 0)
	
	// Calculate duration between them
	$duration1:=cs.Duration.new().between($dt1; $dt2)
	$t.assert.areEqual($t; 43200000; $duration1.totalMilliseconds; "Should be 12 hours")
	
	// Add duration to first DateTime
	$dt3:=$dt1.plusDuration($duration1)
	$t.assert.isTrue($t; $dt3.equals($dt2); "Adding duration should reach second DateTime")
	
	// Create another duration and add them conceptually
	$duration2:=cs.Duration.new().ofHours(12)
	$totalDuration:=cs.Duration.new($duration1.totalMilliseconds+$duration2.totalMilliseconds)
	$t.assert.areEqual($t; 86400000; $totalDuration.totalMilliseconds; "Total should be 24 hours")
	
	// #tags: integration
Function test_NegativeDurationWorkflow($t : cs.Testing.Testing)
	var $dt1; $dt2; $result : cs.DateTime
	var $duration : cs.Duration
	
	// Create DateTime and negative duration
	$dt1:=cs.DateTime.new().fromUTCParts(2024; 1; 2; 0; 0; 0; 0)
	$duration:=cs.Duration.new().ofDays(-1)
	
	// Add negative duration (go back in time)
	$dt2:=$dt1.plusDuration($duration)
	
	$t.assert.areEqual($t; 2024; $dt2.year; "Year should be same")
	$t.assert.areEqual($t; 1; $dt2.month; "Month should be same")
	$t.assert.areEqual($t; 1; $dt2.day; "Should go back one day")
	
	// #tags: integration
Function test_ComponentsVsTotalMilliseconds_Consistency($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $reconstructedMs : Real
	
	// Create complex duration
	$duration:=cs.Duration.new(93784567)  // Random complex value
	
	// Reconstruct from components
	$reconstructedMs:=($duration._days*86400000)\
		+($duration._hours*3600000)\
		+($duration._minutes*60000)\
		+($duration._seconds*1000)\
		+$duration._millisecond
	
	$t.assert.areEqual($t; $duration.totalMilliseconds; $reconstructedMs; "Components should sum to total milliseconds")
	
	// #tags: integration
Function test_RoundTripConversion($t : cs.Testing.Testing)
	var $original; $fromFactory; $fromConstructor : cs.Duration
	var $ms : Real
	
	$ms:=123456789
	
	// Create via constructor
	$original:=cs.Duration.new($ms)
	
	// Create via factory
	$fromFactory:=cs.Duration.new().fromMilliseconds($ms)
	
	$t.assert.areEqual($t; $original.totalMilliseconds; $fromFactory.totalMilliseconds; "Both creation methods should produce same result")
	$t.assert.areEqual($t; $original._days; $fromFactory._days; "Days component should match")
	$t.assert.areEqual($t; $original._hours; $fromFactory._hours; "Hours component should match")
	$t.assert.areEqual($t; $original._minutes; $fromFactory._minutes; "Minutes component should match")
	$t.assert.areEqual($t; $original._seconds; $fromFactory._seconds; "Seconds component should match")
	$t.assert.areEqual($t; $original._millisecond; $fromFactory._millisecond; "Millisecond component should match")
	
	// #tags: edge-case
Function test_VeryLargeDuration($t : cs.Testing.Testing)
	var $duration : cs.Duration
	var $largeMs : Real
	
	$largeMs:=8640000000000  // 100,000 days
	
	$duration:=cs.Duration.new($largeMs)
	
	$t.assert.areEqual($t; $largeMs; $duration.totalMilliseconds; "Should handle very large durations")
	$t.assert.areEqual($t; 100000; $duration._days; "Should correctly extract days from large duration")
	
	// #tags: edge-case
Function test_FractionalUnits($t : cs.Testing.Testing)
	var $duration : cs.Duration
	
	// 1.5 hours = 5400000 ms
	$duration:=cs.Duration.new().ofHours(1.5)
	
	$t.assert.areEqual($t; 5400000; $duration.totalMilliseconds; "Should handle fractional hours")
	$t.assert.areEqual($t; 0; $duration._days; "Should have 0 days")
	$t.assert.areEqual($t; 1; $duration._hours; "Should have 1 hour")
	$t.assert.areEqual($t; 30; $duration._minutes; "Should have 30 minutes")
	
	