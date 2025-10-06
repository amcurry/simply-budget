import SwiftUI
import Charts

struct ReportsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Reports").font(.title2).bold().padding()
                Text("Monthly and category charts coming soon").foregroundColor(.secondary)
                Spacer()
            }
            .navigationTitle("Reports")
        }
    }
}
