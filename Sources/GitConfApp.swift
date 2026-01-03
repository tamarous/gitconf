import SwiftUI

@main
struct GitConfApp: App {
    private let icon: NSImage? = {
        if let url = Bundle.module.url(forResource: "MenuBarIcon", withExtension: "pdf"),
           let img = NSImage(contentsOf: url) {
            img.isTemplate = true
            return img
        }
        return nil
    }()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            if let nsImage = icon {
                Image(nsImage: nsImage)
            } else {
                Image(systemName: "diagram.branch")
            }
        }
        .menuBarExtraStyle(.window)
    }
}
