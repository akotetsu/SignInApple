import Foundation

struct AppleUser: Equatable {
    let id: String               // Appleから付与される固定ID（同一DeveloperTeam内で同一）
    var givenName: String?       // 初回サインイン時のみ得られる可能性
    var familyName: String?
    var email: String?           // 初回のみのことが多い
}
