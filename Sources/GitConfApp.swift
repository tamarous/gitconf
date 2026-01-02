import SwiftUI

@main
struct GitConfApp: App {
    var body: some Scene {
        MenuBarExtra("GitConf", systemImage: "gearshape.fill") {
            ContentView()
        }
        .menuBarExtraStyle(.window)
    }
}
