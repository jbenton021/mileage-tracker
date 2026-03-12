//
//  ReportsView.swift
//  MileageTracker
//
//  Created by Joshua Benton on 3/11/26.
//

import SwiftUI

struct ReportsView: View {
    @EnvironmentObject var tripStore: TripStore
    
    var currentYear: Int {
        Calendar.current.component(.year, from: Date())
    }
    
    var body: some View {
        List {
            Section("Year \(String(currentYear))") {
                LabeledContent("Business Miles",
                             value: String(format: "%.1f mi", 
                                        tripStore.businessMiles(for: currentYear)))
                LabeledContent("Total Miles",
                             value: String(format: "%.1f mi",
                                        tripStore.totalMiles(for: currentYear)))
                LabeledContent("IRS Rate", value: "$0.67/mile")
                LabeledContent("Estimated Deduction", 
                             value: String(format: "$%.2f", 
                                        tripStore.taxDeduction(for: currentYear)))
                    .fontWeight(.bold)
            }
            
            Section("Summary") {
                let total = tripStore.trips.count
                let business = tripStore.trips.filter { $0.isBusinessTrip == true }.count
                let personal = tripStore.trips.filter { $0.isBusinessTrip == false }.count
                let unclassified = tripStore.trips.filter { $0.isBusinessTrip == nil }.count
                
                LabeledContent("Total Trips", value: "\(total)")
                LabeledContent("Business", value: "\(business)")
                LabeledContent("Personal", value: "\(personal)")
                LabeledContent("Unclassified", value: "\(unclassified)")
                    .foregroundStyle(unclassified > 0 ? .orange : .primary)
            }
            
            Section {
                Button("Export to CSV") {
                    exportCSV()
                }
                
                Button("Share Report") {
                    // Implement share sheet
                }
            }
        }
        .navigationTitle("Reports")
    }
    
    func exportCSV() {
        var csv = "Date,Start,End,Miles,Type,Notes\n"
        for trip in tripStore.trips {
            let type = trip.isBusinessTrip == true ? "Business" : 
                       trip.isBusinessTrip == false ? "Personal" : "Unclassified"
            let line = "\(trip.startDate),\"\(trip.startAddress ?? "")\",\"\(trip.endAddress ?? "")\",\(String(format: "%.1f", trip.distanceMiles)),\(type),\"\(trip.notes ?? "")\"\n"
            csv += line
        }
        // Save/share the CSV file...
    }
}
