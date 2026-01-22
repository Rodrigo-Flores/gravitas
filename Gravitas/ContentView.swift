// MARK: - ContentView.swift

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: AppTab = .oneRepMax
    
    var body: some View {
        TabView(selection: $selectedTab) {
            OneRepMaxView()
                .tabItem {
                    Label(
                        String(localized: "tab.oneRepMax"),
                        systemImage: "function"
                    )
                }
                .tag(AppTab.oneRepMax)
            
            BarBuilderView()
                .tabItem {
                    Label(
                        String(localized: "tab.barBuilder"),
                        systemImage: "scalemass"
                    )
                }
                .tag(AppTab.barBuilder)
        }
        .tint(.cyan)
        .preferredColorScheme(.dark)
    }
}

enum AppTab: Hashable {
    case oneRepMax
    case barBuilder
}

#Preview {
    ContentView()
}
