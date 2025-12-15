//
//  ContentView.swift
//  Dominion
//
//  Main navigation container
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = FocusViewModel()
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Dashboard")
                }
                .tag(0)

            TimerView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "timer")
                    Text("Focus")
                }
                .tag(1)

            StatsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Analytics")
                }
                .tag(2)
        }
        .tint(DominionColors.accentGreen)
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.setModelContext(modelContext)
            configureTabBarAppearance()
        }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(DominionColors.backgroundDark)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
        .modelContainer(for: FocusSession.self, inMemory: true)
}
