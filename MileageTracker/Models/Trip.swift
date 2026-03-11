//
//  Trip.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//


import Foundation
import SwiftData
import CoreLocation

@Model
class Trip {
    var id: UUID
    var startDate: Date
    var endDate: Date?
    var startAddress: String?
    var endAddress: String?
    var distanceMiles: Double
    var isBusinessTrip: Bool?
    var notes: String?
    var routeData: Data?  // We'll store encoded coordinates here
    var isActive: Bool
    
    init() {
        self.id = UUID()
        self.startDate = Date()
        self.distanceMiles = 0.0
        self.isActive = true
    }
    
    // Computed property to work with coordinates
    var routeCoordinates: [CodableCoordinate] {
        get {
            guard let data = routeData else { return [] }
            return (try? JSONDecoder().decode([CodableCoordinate].self, 
                                               from: data)) ?? []
        }
        set {
            routeData = try? JSONEncoder().encode(newValue)
        }
    }
}