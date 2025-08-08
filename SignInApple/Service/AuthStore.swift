import Foundation

protocol AuthStore {
    func saveUserID(_ id: String) throws
    func loadUserID() -> String?
    func clear() throws
}
