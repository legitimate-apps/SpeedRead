//  ContentView.swift
import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var syncService: WatchSyncService

    init(defaults: UserDefaults = .standard) {
        _hasCompletedOnboarding = AppStorage(wrappedValue: false, "hasCompletedOnboarding", store: defaults)
    }

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                LibraryView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
        .task {
            syncService.configure(modelContext: modelContext)
            syncService.activate()
            ServerPositionSync.shared.configure(modelContainer: modelContext.container)
            ServerAnnotationSync.shared.configure(modelContainer: modelContext.container)
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .background else { return }
            // Leaving the app is the moment a place must reach the server: the next reader may
            // be picked up within seconds.
            ServerPositionSync.shared.flushInBackground()
            ServerAnnotationSync.shared.flushInBackground()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Book.self, inMemory: true)
        .environmentObject(WatchSyncService.shared)
}
