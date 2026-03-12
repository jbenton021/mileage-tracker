//
//  TripStore.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//


import SwiftData
import Combine
import SwiftUI

class TripStore: ObservableObject {
    
    let modelContext: ModelContext
    private var cancellables = Set<AnyCancellable>()
    
    @Published var trips: [Trip] = []
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        
        // Listen for completed trips
        LocationService.shared.tripEnded
            .receive(on: DispatchQueue.main)
            .sink { [weak self] trip in
                self?.saveTrip(trip)
            }
            .store(in: &cancellables)
        
        fetchTrips()
    }
    
    func fetchTrips() {
        let descriptor = FetchDescriptor<Trip>(
            predicate: #Predicate<Trip> { trip in
                        trip.isActive == false
                    },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        trips = (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func saveTrip(_ trip: Trip) {
        modelContext.insert(trip)
        try? modelContext.save()
        fetchTrips()
    }
    
    func classifyTrip(_ trip: Trip, isBusiness: Bool) {
        trip.isBusinessTrip = isBusiness
        try? modelContext.save()
        fetchTrips()
    }
    
    func deleteTrip(_ trip: Trip) {
        modelContext.delete(trip)
        try? modelContext.save()
        fetchTrips()
    }
    
    var unclassifiedCount: Int {
        trips.filter { trip in trip.isBusinessTrip == nil }.count
    }
    
    func businessMiles(for year: Int) -> Double {
        trips
            .filter { trip in trip.isBusinessTrip == true }
            .filter { trip in Calendar.current.component(.year, from: trip.startDate) == year }
            .reduce(0.0) { total, trip in
                        total + trip.distanceMiles
                    }

    }
    
    func totalMiles(for year: Int) -> Double {
        trips
            .filter { trip in Calendar.current.component(.year, from: trip.startDate) == year }
            .reduce(0.0) { total, trip in
                        total + trip.distanceMiles
                    }
    }
    
    func taxDeduction(for year: Int, ratePerMile: Double = 0.67) -> Double {
            businessMiles(for: year) * ratePerMile
    }

}
