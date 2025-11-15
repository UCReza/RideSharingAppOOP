#include <iostream>
#include <vector>
#include <string>
#include <iomanip>

using namespace std;

//Demonstrating Encapsulation
class Ride {
protected:
    int rideID;
    string pickupLocation;
    string dropoffLocation;
    double distance;
    double baseFareRate;

public:
    Ride(int id, string pickup, string dropoff, double dist)
        : rideID(id), pickupLocation(pickup), dropoffLocation(dropoff), 
          distance(dist), baseFareRate(2.5) {}

    virtual ~Ride() {}

    // Virtual method for polymorphism
    virtual double fare() const {
        return distance * baseFareRate;
    }

    virtual string getRideType() const {
        return "Standard";
    }

    void rideDetails() const {
        cout << "\n--- Ride Details ---" << endl;
        cout << "Ride ID: " << rideID << endl;
        cout << "Type: " << getRideType() << endl;
        cout << "Pickup: " << pickupLocation << endl;
        cout << "Dropoff: " << dropoffLocation << endl;
        cout << "Distance: " << distance << " miles" << endl;
        cout << "Fare: $" << fixed << setprecision(2) << fare() << endl;
    }

    int getRideID() const { return rideID; }
    double getDistance() const { return distance; }
};

// StandardRide - Inheritance and Polymorphism
class StandardRide : public Ride {
public:
    StandardRide(int id, string pickup, string dropoff, double dist)
        : Ride(id, pickup, dropoff, dist) {
        baseFareRate = 2.5;
    }

    double fare() const override {
        return distance * baseFareRate + 3.0; // Base fee + distance charge
    }

    string getRideType() const override {
        return "Standard";
    }
};

// PremiumRide - Inheritance and Polymorphism
class PremiumRide : public Ride {
private:
    double premiumMultiplier;

public:
    PremiumRide(int id, string pickup, string dropoff, double dist)
        : Ride(id, pickup, dropoff, dist), premiumMultiplier(1.8) {
        baseFareRate = 4.0;
    }

    double fare() const override {
        return (distance * baseFareRate * premiumMultiplier) + 5.0;
    }

    string getRideType() const override {
        return "Premium";
    }
};

// LuxuryRide - Additional ride type for more polymorphism demonstration
class LuxuryRide : public Ride {
private:
    double luxuryFee;

public:
    LuxuryRide(int id, string pickup, string dropoff, double dist)
        : Ride(id, pickup, dropoff, dist), luxuryFee(15.0) {
        baseFareRate = 6.0;
    }

    double fare() const override {
        return (distance * baseFareRate) + luxuryFee;
    }

    string getRideType() const override {
        return "Luxury";
    }
};

// Driver Class demonstrating Encapsulation
class Driver {
private:
    int driverID;
    string name;
    double rating;
    vector<Ride*> assignedRides; // Private member - encapsulation

public:
    Driver(int id, string driverName, double rate)
        : driverID(id), name(driverName), rating(rate) {}

    void addRide(Ride* ride) {
        assignedRides.push_back(ride);
        cout << "Ride " << ride->getRideID() << " assigned to driver " << name << endl;
    }

    void getDriverInfo() const {
        cout << "\n=== Driver Information ===" << endl;
        cout << "Driver ID: " << driverID << endl;
        cout << "Name: " << name << endl;
        cout << "Rating: " << fixed << setprecision(1) << rating << "/5.0" << endl;
        cout << "Total Rides Completed: " << assignedRides.size() << endl;
        
        if (!assignedRides.empty()) {
            double totalEarnings = 0;
            cout << "\nCompleted Rides:" << endl;
            for (const auto& ride : assignedRides) {
                cout << "  - Ride #" << ride->getRideID() 
                     << " (" << ride->getRideType() << "): $" 
                     << fixed << setprecision(2) << ride->fare() << endl;
                totalEarnings += ride->fare();
            }
            cout << "Total Earnings: $" << fixed << setprecision(2) << totalEarnings << endl;
        }
    }

    string getName() const { return name; }
};

// Rider Class demonstrating Encapsulation
class Rider {
private:
    int riderID;
    string name;
    vector<Ride*> requestedRides; // Private member - encapsulation

public:
    Rider(int id, string riderName)
        : riderID(id), name(riderName) {}

    void requestRide(Ride* ride) {
        requestedRides.push_back(ride);
        cout << "Ride " << ride->getRideID() << " requested by " << name << endl;
    }

    void viewRides() const {
        cout << "\n=== Rider Information ===" << endl;
        cout << "Rider ID: " << riderID << endl;
        cout << "Name: " << name << endl;
        cout << "Total Rides Requested: " << requestedRides.size() << endl;
        
        if (!requestedRides.empty()) {
            double totalSpent = 0;
            cout << "\nRide History:" << endl;
            for (const auto& ride : requestedRides) {
                cout << "  - Ride #" << ride->getRideID() 
                     << " (" << ride->getRideType() << "): $" 
                     << fixed << setprecision(2) << ride->fare() << endl;
                totalSpent += ride->fare();
            }
            cout << "Total Amount Spent: $" << fixed << setprecision(2) << totalSpent << endl;
        }
    }

    string getName() const { return name; }
};

// Main function demonstrating the system
int main() {
    cout << "========================================" << endl;
    cout << "   RIDE SHARING SYSTEM DEMONSTRATION   " << endl;
    cout << "========================================\n" << endl;

    // Create riders
    Rider rider1(101, "Reza Shrestha");
    Rider rider2(102, "Sujan Lamgade");

    // Create drivers
    Driver driver1(201, "Hari Bahadur", 4.8);
    Driver driver2(202, "Ram Bahadur", 4.9);

    // Create different types of rides - demonstrating Polymorphism
    vector<Ride*> allRides;
    
    Ride* ride1 = new StandardRide(1, "Downtown", "Airport", 12.5);
    Ride* ride2 = new PremiumRide(2, "Mall", "Hotel", 8.3);
    Ride* ride3 = new LuxuryRide(3, "Office", "Restaurant", 5.2);
    Ride* ride4 = new StandardRide(4, "Home", "Stadium", 15.0);
    
    allRides.push_back(ride1);
    allRides.push_back(ride2);
    allRides.push_back(ride3);
    allRides.push_back(ride4);

    // Demonstrate system functionality
    cout << ">>> Riders requesting rides..." << endl;
    rider1.requestRide(ride1);
    rider1.requestRide(ride2);
    rider2.requestRide(ride3);
    rider2.requestRide(ride4);

    cout << "\n>>> Assigning rides to drivers..." << endl;
    driver1.addRide(ride1);
    driver1.addRide(ride3);
    driver2.addRide(ride2);
    driver2.addRide(ride4);

    // Demonstrate Polymorphism - calling overridden methods
    cout << "\n\n>>> POLYMORPHISM DEMONSTRATION <<<" << endl;
    cout << "Displaying all rides using polymorphic behavior:\n" << endl;
    
    for (const auto& ride : allRides) {
        ride->rideDetails(); // Polymorphic call
    }

    // Display driver and rider information
    driver1.getDriverInfo();
    driver2.getDriverInfo();
    rider1.viewRides();
    rider2.viewRides();

    // Cleanup
    for (auto ride : allRides) {
        delete ride;
    }

    cout << "\n========================================" << endl;
    cout << "   System demonstration completed!     " << endl;
    cout << "========================================" << endl;

    return 0;
}