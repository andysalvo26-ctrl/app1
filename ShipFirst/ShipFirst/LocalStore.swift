import Foundation

enum LocalStore {
    private static let packageKey = "shipfirst.build_package.v1"

    static func savePackage(_ package: BuildPackage) {
        if let data = try? JSONEncoder().encode(package) {
            UserDefaults.standard.setValue(data, forKey: packageKey)
        }
    }

    static func loadPackage() -> BuildPackage? {
        guard let data = UserDefaults.standard.data(forKey: packageKey) else { return nil }
        return try? JSONDecoder().decode(BuildPackage.self, from: data)
    }

    static func clearPackage() {
        UserDefaults.standard.removeObject(forKey: packageKey)
    }
}
