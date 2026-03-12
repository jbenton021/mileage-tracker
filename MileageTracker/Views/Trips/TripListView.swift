//
//  TripListView.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//


import SwiftUI

struct TripListView: View {
    @EnvironmentObject var tripStore: TripStore
    @EnvironmentObject var locationService: LocationService
    
    var body: some View {
        NavigationStack {
            List {
                // Active trip banner
                if locationService.currentTrip != nil {
                    Section {
                        HStack {
                            Image(systemName: "car.fill")
                                .foregroundStyle(.blue)
                            VStack(alignment: .leading) {
                                Text("Trip in Progress")
                                    .font(.headline)
                                Text(String(format: "%.1f miles", 
                                     locationService.currentTrip?.distanceMiles ?? 0))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            ProgressView()
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // Completed trips
                Section("Recent Trips") {
                    if tripStore.trips.isEmpty {
                        ContentUnavailableView(
                            "No Trips Yet",
                            systemImage: "car.circle",
                            description: Text("Start driving and trips will appear here automatically.")
                        )
                    } else {
                        ForEach(tripStore.trips) { trip in
                            NavigationLink(destination: TripDetailView(trip: trip)) {
                                TripRow(trip: trip)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                tripStore.deleteTrip(tripStore.trips[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("Mileage Tracker")
            .refreshable {
                tripStore.fetchTrips()
            }
            .navigationTitle("My Trips")
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                NavigationLink(destination: ReportsView()) {
                                    Image(systemName: "chart.bar")
                                }
                            }
                        }
        }
    }
}

struct TripRow: View {
    let trip: Trip
    
    var body: some View {
        HStack {
            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(trip.startDate, style: .date)
                    .font(.headline)
                
                HStack {
                    Text(trip.startDate, style: .time)
                    if let end = trip.endDate {
                        Text("→")
                        Text(end, style: .time)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                
                if let from = trip.startAddress {
                    Text(from)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            Text(String(format: "%.1f mi", trip.distanceMiles))
                .font(.title3.monospacedDigit())
                .fontWeight(.semibold)
        }
        .padding(.vertical, 2)
    }
    
    var statusColor: Color {
        switch trip.isBusinessTrip {
        case true: return .green
        case false: return .gray
        default: return .orange
        }
    }
}
