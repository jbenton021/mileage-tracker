//
//  CodableCoordinate.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//


import Foundation
import CoreLocation

struct CodableCoordinate: Codable {
    let latitude: Double
    let longitude: Double
    let timestamp: Date
    let speed: Double
    
    var clCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    init(from location: CLLocation) {
        self.latitude = location.coordinate.latitude
        self.longitude = location.coordinate.longitude
        self.timestamp = location.timestamp
        self.speed = location.speed * 2.23694  // m/s to mph
    }
    
    init(latitude: Double, longitude: Double, timestamp: Date, speed: Double) {
        self.latitude = latitude
        self.longitude = longitude
        self.timestamp = timestamp
        self.speed = speed
    }
}