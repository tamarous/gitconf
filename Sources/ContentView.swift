import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject var appState = AppState()
    @State private var selectedTab = "identity"
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Git Global Settings")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                Spacer()
                if appState.isLoading {
                    ProgressView()
                        .controlSize(.small)
                }
                Button(action: {
                    Task { await appState.refresh() }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.plain)
                .help("Refresh Configs")
                .disabled(appState.isLoading)
                .focusable(false)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(Color(nsColor: .windowBackgroundColor))
            
            Divider()
            
            // Main Content with Tabs
            HStack(spacing: 0) {
                // Sidebar Tabs
                VStack(spacing: 0) {
                    ForEach(appState.categories) { category in
                        Button(action: {
                            selectedTab = category.id
                        }) {
                            HStack {
                                Image(systemName: category.icon)
                                    .frame(width: 20)
                                Text(category.name)
                                Spacer()
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 10)
                            .background(selectedTab == category.id ? Color.accentColor.opacity(0.1) : Color.clear)
                            .cornerRadius(6)
                        }
                        .buttonStyle(.plain)
                        .focusable(false)
                        .padding(.horizontal, 8)
                        .padding(.top, 4)
                    }
                    Spacer()
                }
                .frame(width: 160)
                .background(Color(nsColor: .controlBackgroundColor))
                
                Divider()
                
                // Config List
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        if let category = appState.categories.first(where: { $0.id == selectedTab }) {
                            Text(category.name)
                                .font(.title3)
                                .fontWeight(.semibold)
                                .padding(.bottom, 8)
                            
                            ForEach(category.items) { item in
                                ConfigRowView(item: item, appState: appState)
                            }
                        }
                    }
                    .padding()
                }
                .frame(minWidth: 300, minHeight: 300)
            }
            
            Divider()
            
            // Footer
            HStack(alignment: .center) {
                Button(action: {
                    if let url = Bundle.main.url(forResource: "help", withExtension: "html") {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "questionmark.circle")
                        Text("Help")
                    }
                }
                .help("Open detailed help documentation")
                .controlSize(.regular)
                
                Spacer()
                
                if let error = appState.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Spacer()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .controlSize(.regular)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(minWidth: 500, minHeight: 450)
        .task {
            await appState.refresh()
        }
    }
}

struct ConfigRowView: View {
    let item: GitConfigItem
    @ObservedObject var appState: AppState
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.label)
                    .fontWeight(.medium)
                Spacer()
                Text(item.key)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            if let desc = item.description {
                Text(desc)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            switch item.type {
            case .boolean:
                HStack {
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { appState.getConfig(key: item.key) == "true" },
                        set: { newValue in
                            Task { await appState.updateConfig(key: item.key, value: newValue ? "true" : "false") }
                        }
                    ))
                    .labelsHidden()
                    .toggleStyle(.switch)
                }
                
            case .options(let options):
                Picker("", selection: Binding(
                    get: { appState.getConfig(key: item.key) },
                    set: { newValue in
                        Task { await appState.updateConfig(key: item.key, value: newValue) }
                    }
                )) {
                    ForEach(options, id: \.self) { option in
                        if option.isEmpty {
                            if let defaultVal = item.defaultValue {
                                Text("Default (\(defaultVal))").tag(option)
                            } else {
                                Text("Default (Unset)").tag(option)
                            }
                        } else {
                            Text(option).tag(option)
                        }
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
                
            case .string:
                StringConfigRow(item: item, appState: appState)
            }
        }
        .padding(10)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct StringConfigRow: View {
    let item: GitConfigItem
    @ObservedObject var appState: AppState
    @State private var value: String = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading) {
            TextField(item.description ?? "", text: $value)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit {
                    Task { await appState.updateConfig(key: item.key, value: value) }
                }
                .onChange(of: isFocused) { focused in
                    if !focused {
                        // Also save on blur
                        if value != appState.getConfig(key: item.key) {
                            Task { await appState.updateConfig(key: item.key, value: value) }
                        }
                    }
                }
        }
        .onAppear {
            value = appState.getConfig(key: item.key)
        }
        .onChange(of: appState.configs[item.key]) { newValue in
            // Update local value if external change happens (e.g. refresh)
            // But only if not focused to avoid overwriting user typing
            if !isFocused {
                value = newValue ?? ""
            }
        }
    }
}
