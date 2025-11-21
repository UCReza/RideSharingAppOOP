"====================================================
 Ride, StandardRide, PremiumRide, Driver, Rider
 With fare printed in dollars (but stored in cents)
 Save as: main.gst
 Run with: gst main.gst
===================================================="

"==================== Base class: Ride ===================="

Object subclass: Ride [
    | rideID pickupLocation dropoffLocation distanceInMiles fareInCents |

    "----- class-side constructor -----"
    Ride class >> rideID: anID pickup: pickupString dropoff: dropoffString distance: aNumber [
        | r |
        r := self basicNew.
        r
            rideID: anID;
            pickupLocation: pickupString;
            dropoffLocation: dropoffString;
            distanceInMiles: aNumber.
        ^ r
    ]

    "----- setters -----"
    rideID: anID              [ rideID := anID ]
    pickupLocation: aString   [ pickupLocation := aString ]
    dropoffLocation: aString  [ dropoffLocation := aString ]
    distanceInMiles: aNumber  [ distanceInMiles := aNumber ]

    "----- getters -----"
    rideID          [ ^ rideID ]
    pickupLocation  [ ^ pickupLocation ]
    dropoffLocation [ ^ dropoffLocation ]
    distanceInMiles [ ^ distanceInMiles ]
    fareInCents     [ ^ self calculateFareInCents ]

    "Convenience fare() method (returns cents)"
    fare [
        ^ self fareInCents
    ]

    "----- core fare calculation (overridden in subclasses) -----"
    calculateFareInCents [
        | baseRateCents |
        baseRateCents := 125.  "Default: $1.25 per mile = 125 cents"
        fareInCents := distanceInMiles * baseRateCents.
        ^ fareInCents
    ]

    "Format internal cents as a $XX.YY string (dollars)"
    formattedFareString [
        | dollars cents |
        dollars := self fareInCents // 100.
        cents   := self fareInCents \\ 100.

        ^ String streamContents: [:s |
            s nextPutAll: dollars printString.
            s nextPutAll: '.'.   "decimal point as a string"
            (cents < 10)
                ifTrue: [
                    s nextPutAll: '0'.
                    s nextPutAll: cents printString
                ]
                ifFalse: [
                    s nextPutAll: cents printString
                ].
        ]
    ]

    rideDetails [
        ^ String streamContents: [:s |
            s
                nextPutAll: 'Ride #'; nextPutAll: rideID printString; cr;
                nextPutAll: '  Type: '; nextPutAll: (self class name asString); cr;
                nextPutAll: '  Pickup: '; nextPutAll: pickupLocation; cr;
                nextPutAll: '  Dropoff: '; nextPutAll: dropoffLocation; cr;
                nextPutAll: '  Distance: '; nextPutAll: distanceInMiles printString; nextPutAll: ' miles'; cr;
                nextPutAll: '  Fare: $'; nextPutAll: self formattedFareString
        ]
    ]
].

"==================== Subclass: StandardRide ===================="

Ride subclass: StandardRide [

    "Standard rides: medium rate"
    calculateFareInCents [
        | rateCents |
        rateCents := 150.  "standard: $1.50 per mile = 150 cents"
        fareInCents := distanceInMiles * rateCents.
        ^ fareInCents
    ]
].

"==================== Subclass: PremiumRide ===================="

Ride subclass: PremiumRide [

    "Premium rides: higher rate + surge"
    calculateFareInCents [
        | baseRateCents surgePercent |
        baseRateCents := 250.   "premium: $2.50/mile = 250 cents"
        surgePercent := 120.    "20% surge -> 120% of base"
        fareInCents := (distanceInMiles * baseRateCents * surgePercent) // 100.
        ^ fareInCents
    ]
].

"==================== Driver class ===================="

Object subclass: Driver [
    | driverID name rating assignedRides |

    "----- class-side constructor -----"
    Driver class >> id: anID name: aName rating: aRating [
        | d |
        d := self basicNew.
        d
            driverID: anID;
            name: aName;
            rating: aRating;
            initAssignedRides.
        ^ d
    ]

    "----- internal initialization for rides list -----"
    initAssignedRides [
        assignedRides := OrderedCollection new
    ]

    "----- basic accessors -----"
    driverID       [ ^ driverID ]
    driverID: anID [ driverID := anID ]

    name       [ ^ name ]
    name: aStr [ name := aStr ]

    rating          [ ^ rating ]
    rating: aNumber [ rating := aNumber ]

    "----- encapsulated rides API -----"
    addRide: aRide [
        assignedRides add: aRide
    ]

    totalRides [
        ^ assignedRides size
    ]

    "Return a copy to preserve encapsulation"
    assignedRidesCopy [
        ^ assignedRides copy
    ]

    getDriverInfo [
        ^ String streamContents: [:s |
            s
                nextPutAll: 'Driver #'; nextPutAll: driverID printString; cr;
                nextPutAll: '  Name: '; nextPutAll: name; cr;
                nextPutAll: '  Rating: '; nextPutAll: rating printString; cr;
                nextPutAll: '  Completed rides: '; nextPutAll: (self totalRides printString)
        ]
    ]
].

"==================== Rider class ===================="

Object subclass: Rider [
    | riderID name requestedRides |

    "----- class-side constructor -----"
    Rider class >> id: anID name: aName [
        | r |
        r := self basicNew.
        r
            riderID: anID;
            name: aName;
            initRequestedRides.
        ^ r
    ]

    "----- internal initialization for requested rides list -----"
    initRequestedRides [
        requestedRides := OrderedCollection new
    ]

    "----- basic accessors -----"
    riderID        [ ^ riderID ]
    riderID: anID  [ riderID := anID ]

    name        [ ^ name ]
    name: aStr  [ name := aStr ]

    "----- encapsulated rides API -----"
    requestRide: aRide [
        requestedRides add: aRide
    ]

    requestedRidesCopy [
        ^ requestedRides copy
    ]

    "Return a string with all ride details"
    viewRides [
        requestedRides isEmpty
            ifTrue: [ ^ 'No rides requested yet.' ].

        ^ String streamContents: [:s |
            requestedRides do: [:ride |
                s nextPutAll: (ride rideDetails); cr; cr
            ]
        ]
    ]

    getRiderInfo [
        ^ String streamContents: [:s |
            s
                nextPutAll: 'Rider #'; nextPutAll: riderID printString; cr;
                nextPutAll: '  Name: '; nextPutAll: name; cr;
                nextPutAll: '  Requested rides: '; nextPutAll: (requestedRides size printString)
        ]
    ]
].

"==================== Demo / System Output ===================="

| rider1 rider2
  driver1 driver2
  ride1 ride2 ride3 ride4
  rides
  driverRides riderRides
  totalCents dollars cents |

"Header"
'========================================' displayNl.
'   RIDE SHARING SYSTEM DEMONSTRATION   ' displayNl.
'========================================' displayNl.

"Create riders"
rider1 := Rider id: 101 name: 'Reza Shrestha'.
rider2 := Rider id: 102 name: 'Sujan Lamgade'.

"Create drivers"
driver1 := Driver id: 201 name: 'Hari Bahadur' rating: '4.8/5.0'.
driver2 := Driver id: 202 name: 'Ram Bahadur'  rating: '4.9/5.0'.


"Create rides (use integers for distance to keep cents clean)"
ride1 := StandardRide
    rideID: 1
    pickup: 'Downtown'
    dropoff: 'Airport'
    distance: 12.

ride2 := PremiumRide
    rideID: 2
    pickup: 'Mall'
    dropoff: 'Hotel'
    distance: 8.

ride3 := PremiumRide
    rideID: 3
    pickup: 'Office'
    dropoff: 'Restaurant'
    distance: 5.

ride4 := StandardRide
    rideID: 4
    pickup: 'Home'
    dropoff: 'Stadium'
    distance: 15.

rides := OrderedCollection new.
rides
    add: ride1;
    add: ride2;
    add: ride3;
    add: ride4.

'' displayNl.
'>>> Riders requesting rides...' displayNl.
rider1 requestRide: ride1.
('Ride ', ride1 rideID printString, ' requested by ', rider1 name) displayNl.

rider1 requestRide: ride2.
('Ride ', ride2 rideID printString, ' requested by ', rider1 name) displayNl.

rider2 requestRide: ride3.
('Ride ', ride3 rideID printString, ' requested by ', rider2 name) displayNl.

rider2 requestRide: ride4.
('Ride ', ride4 rideID printString, ' requested by ', rider2 name) displayNl.

'' displayNl.
'>>> Assigning rides to drivers...' displayNl.
driver1 addRide: ride1.
('Ride ', ride1 rideID printString, ' assigned to driver ', driver1 name) displayNl.
driver1 addRide: ride3.
('Ride ', ride3 rideID printString, ' assigned to driver ', driver1 name) displayNl.
driver2 addRide: ride2.
('Ride ', ride2 rideID printString, ' assigned to driver ', driver2 name) displayNl.
driver2 addRide: ride4.
('Ride ', ride4 rideID printString, ' assigned to driver ', driver2 name) displayNl.

'' displayNl.
'>>> POLYMORPHISM DEMONSTRATION <<<' displayNl.
'Displaying all rides using polymorphic behavior:' displayNl.
'' displayNl.

"Polymorphic calls: same interface, different implementations"
rides do: [:ride |
    (ride rideDetails) displayNl.
].

"=== Driver Information for driver1 ==="
driverRides := driver1 assignedRidesCopy.
totalCents := 0.

'' displayNl.
'=== Driver Information ===' displayNl.
('Driver ID: ', driver1 driverID printString) displayNl.
('Name: ', driver1 name) displayNl.
('Rating: ', driver1 rating) displayNl.
('Total Rides Completed: ', driverRides size printString) displayNl.

driverRides isEmpty ifFalse: [
    '' displayNl.
    'Completed Rides:' displayNl.
    driverRides do: [:ride |
        ('  - Ride #', ride rideID printString,
         ' (', ride class name asString, '): $',
         ride formattedFareString) displayNl.
        totalCents := totalCents + ride fareInCents.
    ].
    dollars := totalCents // 100.
    cents := totalCents \\ 100.
    ('Total Earnings: $',
     (String streamContents: [:s |
        s nextPutAll: dollars printString.
        s nextPutAll: '.'.
        (cents < 10 ifTrue: [ s nextPutAll: '0'. ]).
        s nextPutAll: cents printString
     ])) displayNl.
].

"=== Driver Information for driver2 ==="
driverRides := driver2 assignedRidesCopy.
totalCents := 0.

'' displayNl.
'=== Driver Information ===' displayNl.
('Driver ID: ', driver2 driverID printString) displayNl.
('Name: ', driver2 name) displayNl.
('Rating: ', driver2 rating) displayNl.
('Total Rides Completed: ', driverRides size printString) displayNl.

driverRides isEmpty ifFalse: [
    '' displayNl.
    'Completed Rides:' displayNl.
    driverRides do: [:ride |
        ('  - Ride #', ride rideID printString,
         ' (', ride class name asString, '): $',
         ride formattedFareString) displayNl.
        totalCents := totalCents + ride fareInCents.
    ].
    dollars := totalCents // 100.
    cents := totalCents \\ 100.
    ('Total Earnings: $',
     (String streamContents: [:s |
        s nextPutAll: dollars printString.
        s nextPutAll: '.'.
        (cents < 10 ifTrue: [ s nextPutAll: '0'. ]).
        s nextPutAll: cents printString
     ])) displayNl.
].

"=== Rider Information for rider1 ==="
riderRides := rider1 requestedRidesCopy.
totalCents := 0.

'' displayNl.
'=== Rider Information ===' displayNl.
('Rider ID: ', rider1 riderID printString) displayNl.
('Name: ', rider1 name) displayNl.
('Total Rides Requested: ', riderRides size printString) displayNl.

riderRides isEmpty ifFalse: [
    '' displayNl.
    'Ride History:' displayNl.
    riderRides do: [:ride |
        ('  - Ride #', ride rideID printString,
         ' (', ride class name asString, '): $',
         ride formattedFareString) displayNl.
        totalCents := totalCents + ride fareInCents.
    ].
    dollars := totalCents // 100.
    cents := totalCents \\ 100.
    ('Total Amount Spent: $',
     (String streamContents: [:s |
        s nextPutAll: dollars printString.
        s nextPutAll: '.'.
        (cents < 10 ifTrue: [ s nextPutAll: '0'. ]).
        s nextPutAll: cents printString
     ])) displayNl.
].

"=== Rider Information for rider2 ==="
riderRides := rider2 requestedRidesCopy.
totalCents := 0.

'' displayNl.
'=== Rider Information ===' displayNl.
('Rider ID: ', rider2 riderID printString) displayNl.
('Name: ', rider2 name) displayNl.
('Total Rides Requested: ', riderRides size printString) displayNl.

riderRides isEmpty ifFalse: [
    '' displayNl.
    'Ride History:' displayNl.
    riderRides do: [:ride |
        ('  - Ride #', ride rideID printString,
         ' (', ride class name asString, '): $',
         ride formattedFareString) displayNl.
        totalCents := totalCents + ride fareInCents.
    ].
    dollars := totalCents // 100.
    cents := totalCents \\ 100.
    ('Total Amount Spent: $',
     (String streamContents: [:s |
        s nextPutAll: dollars printString.
        s nextPutAll: '.'.
        (cents < 10 ifTrue: [ s nextPutAll: '0'. ]).
        s nextPutAll: cents printString
     ])) displayNl.
].

'' displayNl.
'========================================' displayNl.
'   System demonstration completed!     ' displayNl.
'========================================' displayNl.
