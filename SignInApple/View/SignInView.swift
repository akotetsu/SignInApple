import SwiftUI
import AuthenticationServices

struct SignInView: View {
    @ObservedObject var vm: AuthViewModel

    var body: some View {
        VStack(spacing: 16) {
            if let user = vm.currentUser {
                VStack(spacing: 8) {
                    Text("Signed in")
                        .font(.title2).bold()
                    Text("ID: \(user.id)").font(.caption).foregroundStyle(.secondary)
                    if let g = user.givenName, let f = user.familyName {
                        Text("Name: \(f) \(g)")
                    }
                    if let email = user.email {
                        Text("Email: \(email)")
                    }
                }
                Button("Sign Out") {
                    vm.signOut()
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
            } else {
                SignInWithAppleButton(.signIn,
                    onRequest: { request in
                        vm.configure(request)
                    },
                    onCompletion: { result in
                        vm.handleAuthorization(result)
                    }
                )
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if let msg = vm.errorMessage {
                Text(msg)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Sign in with Apple")
    }
}
