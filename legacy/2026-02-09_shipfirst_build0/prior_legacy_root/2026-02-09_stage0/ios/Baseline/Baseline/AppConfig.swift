import Foundation

enum AppConfig {
    static let supabaseURL = URL(string: "https://kfuilndpvlajsycardtm.supabase.co")!
    static let supabaseAnonKey = "sb_publishable_H28ktZD6dcMsqOM5UM1VtA_96C4V5nF"

    static let functionsBaseURL = supabaseURL.appendingPathComponent("functions/v1")
}
