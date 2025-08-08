import SwiftUI

struct ContentView: View {
    @StateObject private var vm = AuthViewModel(store: KeychainAuthStore())

    var body: some View {
        NavigationStack {
            SignInView(vm: vm)
        }
    }
}
