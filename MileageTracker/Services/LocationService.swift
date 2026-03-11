//
//  LocationService.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//


import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    static let shared = LocationService()
    
    private let locationManager = CLLocationManager()
    
    // Configuration
    let speedThresholdMPH: Double = 15.0
    let stopTimeoutSeconds: TimeInterval = 120
    let minimumTripDistanceMiles: Double = 0.25
    
    // Published state
    @Published var currentTrip: Trip?
    @Published var isTracking = false
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var currentSpeedMPH: Double = 0
    
    // Internal state
    private var lastMovingDate: Date?
    private var stopTimer: Timer?
    private var previousLocation: CLLocation?
    
    // Events
    let tripStarted = PassthroughSubject<Trip, Never>()
    let tripEnded = PassthroughSubject<Trip, Never>()
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.showsBackgroundLocationIndicator = true
        locationManager.pausesLocationUpdatesAutomatically = false
        locationManager.activityType = .automotiveNavigation
    }
    
    func requestPermissions() {
        locationManager.requestAlwaysAuthorization()
    }
    
    func startMonitoring() {
        locationManager.startUpdatingLocation()
        isTracking = true
    }
    
    func stopMonitoring() {
        locationManager.stopUpdatingLocation()
        isTracking = false
    }
    
    // MARK: - CLLocationManagerDelegate
    
    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last,
              location.horizontalAccuracy < 50,
              location.speed >= 0 else { return }
        
        let speedMPH = location.speed * 2.23694
        currentSpeedMPH = max(speedMPH, 0)
        
        if currentTrip == nil {
            if speedMPH >= speedThresholdMPH {
                startNewTrip(at: location)
            }
        } else {
            updateActiveTrip(with: location, speedMPH: speedMPH)
        }
        
        previousLocation = location
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }
    
    // MARK: - Trip Logic
    
    private func startNewTrip(at location: CLLocation) {
        let trip = Trip()
        
        var coords = trip.routeCoordinates
        coords.append(CodableCoordinate(from: location))
        trip.routeCoordinates = coords
        
        currentTrip = trip
        lastMovingDate = Date()
        
        reverseGeocode(location) { [weak self] address in
            trip.startAddress = address
            self?.objectWillChange.send()
        }
        
        tripStarted.send(trip)
        print("🚗 Trip started!")
    }
    
    private func updateActiveTrip(with location: CLLocation, speedMPH: Double) {
        guard let trip = currentTrip else { return }
        
        // Add distance
        if let previous = previousLocation {
            let meters = location.distance(from: previous)
            let miles = meters / 1609.34
            if miles < 5.0 { // ignore GPS teleportation
                trip.distanceMiles += miles
            }
        }
        
        // Record coordinate
        var coords = trip.routeCoordinates
        coords.append(CodableCoordinate(from: location))
        trip.routeCoordinates = coords
        
        // Check if still driving
        if speedMPH >= speedThresholdMPH {
            lastMovingDate = Date()
            cancelStopTimer()
        } else if speedMPH < 5.0 {
            startStopTimerIfNeeded()
        }
    }
    
    func endCurrentTrip() {
        guard let trip = currentTrip else { return }
        
        trip.endDate = Date()
        trip.isActive = false
        
        if let lastCoord = trip.routeCoordinates.last {
            let loc = CLLocation(latitude: lastCoord.latitude,
                                  longitude: lastCoord.longitude)
            reverseGeocode(loc) { address in
                trip.endAddress = address
            }
        }
        
        if trip.distanceMiles >= minimumTripDistanceMiles {
            tripEnded.send(trip)
            print("🏁 Trip ended: \(String(format: "%.1f", trip.distanceMiles)) mi")
        } else {
            print("🚫 Trip discarded (too short)")
        }
        
        currentTrip = nil
        previousLocation = nil
        cancelStopTimer()
    }
    
    // MARK: - Timer
    
    private func startStopTimerIfNeeded() {
        guard stopTimer == nil else { return }
        stopTimer = Timer.scheduledTimer(
            withTimeInterval: stopTimeoutSeconds,
            repeats: false
        ) { [weak self] _ in
            self?.endCurrentTrip()
        }
    }
    
    private func cancelStopTimer() {
        stopTimer?.invalidate()
        stopTimer = nil
    }
    
    // MARK: - Geocoding
    
    private func reverseGeocode(_ location: CLLocation,
                                 completion: @escaping (String?) -> Void) {
        Task {
            let geocoder = CLGeocoder()
            do {
                let placemarks = try await geocoder.reverseGeocodeLocation(location)
                let p = placemarks.first
                let parts: [String?] = [
                    p?.subThoroughfare,
                    p?.thoroughfare,
                    p?.locality,
                    p?.administrativeArea
                ]
                let address = parts.compactMap({ (value: String?) -> String? in
                    return value
                }).joined(separator: " ")

                await MainActor.run {
                    completion(address.isEmpty ? nil : address)
                }
            } catch {
                await MainActor.run {
                    completion(nil)
                }
            }
        }
    }
}
