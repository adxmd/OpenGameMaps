import CoreLocation
import MapKit
import SwiftUI

struct SearchSheet: View {
    @ObservedObject var searchVM: SearchViewModel
    let palette: ThemePalette
    let onSelect: (CLLocationCoordinate2D) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(searchVM.results, id: \.self) { result in
                Button {
                    select(result)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(result.title)
                            .foregroundStyle(.primary)
                        if !result.subtitle.isEmpty {
                            Text(result.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchVM.query, prompt: "Search address or place")
            .navigationTitle("Set Waypoint")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .tint(palette.accentColor)
    }

    private func select(_ result: MKLocalSearchCompletion) {
        Task {
            if let coordinate = await searchVM.resolve(result) {
                onSelect(coordinate)
                dismiss()
            }
        }
    }
}
