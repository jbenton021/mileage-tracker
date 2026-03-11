//
//  MileageTrackerApp.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//

import SwiftUI
import SwiftData

@main
struct MileageTrackerApp: App {
    
    let modelContainer: ModelContainer
    @StateObject private var locationService = LocationService.shared
    @StateObject private var tripStore: TripStore
    
    init() {
        let schema = Schema([Trip.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        let container = try! ModelContainer(for: schema, configurations: config)
        self.modelContainer = container
        
        let store = TripStore(modelContext: container.mainContext)
        _tripStore = StateObject(wrappedValue: store)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(tripStore)
                .environmentObject(locationService)
                .onAppear {
                    locationService.requestPermissions()
                    locationService.startMonitoring()
                }
        }
        .modelContainer(modelContainer)
    }
}
