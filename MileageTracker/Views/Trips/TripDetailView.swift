//
//  TripDetailView.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/10/26.
//


import SwiftUI

struct TripDetailView: View {
    @EnvironmentObject var tripStore: TripStore
    let trip: Trip
    
    var body: some View {
        List {
            Section("Details") {
                LabeledContent("Date") {
                    Text(trip.startDate, style: .date)
                }
                LabeledContent("Distance") {
                    Text(String(format: "%.1f miles", trip.distanceMiles))
                }
                if let start = trip.startAddress {
                    LabeledContent("From", value: start)
                }
                if let end = trip.endAddress {
                    LabeledContent("To", value: end)
                }
            }
            
            Section("Classify This Trip") {
                Button {
                    tripStore.classifyTrip(trip, isBusiness: true)
                } label: {
                    Label("Business",
                          systemImage: trip.isBusinessTrip == true 
                          ? "checkmark.circle.fill" : "circle")
                }
                .tint(.green)
                
                Button {
                    tripStore.classifyTrip(trip, isBusiness: false)
                } label: {
                    Label("Personal",
                          systemImage: trip.isBusinessTrip == false 
                          ? "checkmark.circle.fill" : "circle")
                }
                .tint(.blue)
            }
        }
        .navigationTitle("Trip Details")
    }
}