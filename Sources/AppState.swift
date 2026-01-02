import Foundation
import Combine

@MainActor
class AppState: ObservableObject {
    @Published var configs: [String: String] = [:]
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    // Categories for UI
    let categories = allGitConfigCategories
    
    init() {
        // No longer refreshing on init to avoid blocking
    }
    
    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        
        configs = await GitService.getAllGlobalConfigs()
        errorMessage = nil
    }
    
    func updateConfig(key: String, value: String) async {
        // Optimistically update UI
        configs[key] = value
        
        do {
            try await GitService.setGlobalConfig(key: key, value: value)
            errorMessage = nil
        } catch {
            errorMessage = "Failed to set \(key): \(error.localizedDescription)"
            // Revert on failure
            await refresh()
        }
    }
    
    func getConfig(key: String) -> String {
        return configs[key] ?? ""
    }
}
