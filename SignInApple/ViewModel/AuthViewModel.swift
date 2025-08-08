import SwiftUI
import AuthenticationServices

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var currentUser: AppleUser?
    @Published var errorMessage: String?

    private let store: AuthStore

    init(store: AuthStore) {
        self.store = store
        // 起動時に“擬似ログイン状態”を復元
        if let id = store.loadUserID() {
            currentUser = AppleUser(id: id, givenName: nil, familyName: nil, email: nil)
        }
    }

    // SignInWithAppleButton の onRequest で呼ぶ
    func configure(_ request: ASAuthorizationAppleIDRequest) {
        // 名前とメールは初回のみ返ってくる可能性が高い
        request.requestedScopes = [.fullName, .email]
        // ローカル完結なのでnonce等は省略（Firebase連携時はここでnonceを設定）
    }

    // SignInWithAppleButton の onCompletion で呼ぶ
    func handleAuthorization(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .failure(let error):
            self.errorMessage = (error as NSError).localizedDescription
        case .success(let auth):
            guard let credential = auth.credential as? ASAuthorizationAppleIDCredential else {
                self.errorMessage = "Invalid credential"
                return
            }
            // 固定ユーザーID（同一デベロッパーチーム内で恒久的）
            let userId = credential.user
            let user = AppleUser(
                id: userId,
                givenName: credential.fullName?.givenName,
                familyName: credential.fullName?.familyName,
                email: credential.email
            )
            // Keychainに保存（疑似ログイン状態）
            do {
                try store.saveUserID(userId)
                self.currentUser = user
                self.errorMessage = nil
            } catch {
                self.errorMessage = "保存に失敗しました: \(error.localizedDescription)"
            }
        }
    }

    func signOut() {
        do {
            try store.clear()
            currentUser = nil
        } catch {
            errorMessage = "サインアウトに失敗: \(error.localizedDescription)"
        }
    }
}
