//
//  AppUpdateService.swift
//  Docky
//
//  Fork build: Sparkle is disabled so an upstream update cannot replace
//  this build with one that lacks the fork's fixes. The service keeps its
//  public surface so the settings UI and menu still compile; update
//  checks open the fork's releases page instead.
//

import AppKit
import Combine
import Foundation

final class AppUpdateService: ObservableObject {
    static let shared = AppUpdateService()
    static let feedURLString = "https://github.com/Lorenzogallone/docky/releases"

    @Published private(set) var canCheckForUpdates: Bool = true
    @Published var automaticallyChecksForUpdates: Bool = false
    @Published var automaticallyDownloadsUpdates: Bool = false
    @Published var updateCheckInterval: TimeInterval = 86_400

    private init() {}

    func checkForUpdates() {
        if let url = URL(string: Self.feedURLString) {
            NSWorkspace.shared.open(url)
        }
    }

    func checkForUpdatesInBackground() {}
}
