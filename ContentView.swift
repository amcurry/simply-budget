import SwiftUI
import PhotosUI

struct ContentView: View {
    @StateObject var vm = AppViewModel()

    var body: some View {
        TabView {
            NavigationView {
                VStack { if vm.isLoggedIn { HomeView(vm: vm) } else { AuthView(vm: vm) } }
            }
            .tabItem { Label("Budget", systemImage: "list.bullet") }

            ReportsView()
                .tabItem { Label("Reports", systemImage: "chart.bar") }
        }
        .onAppear { AmbienceStyles.applyAppearance() }
    }
}

class AppViewModel: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var householdId: String = "default-household"
    func signup(email: String, pass: String) async throws {
        // hookup to NetworkManager
        try await NetworkManager.shared.presign(filename: "test")
        DispatchQueue.main.async { self.isLoggedIn = true }
    }
    func login(email: String, pass: String) async throws {
        DispatchQueue.main.async { self.isLoggedIn = true }
    }
}
