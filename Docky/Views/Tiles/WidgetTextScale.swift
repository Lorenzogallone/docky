//
//  WidgetTextScale.swift
//  Docky
//

import SwiftUI

private struct WidgetTextScaleKey: EnvironmentKey {
    static let defaultValue: CGFloat = 1
}

extension EnvironmentValues {
    /// Multiplier applied to text inside built-in widgets. 1 keeps each
    /// widget's tuned sizes. `WidgetTileView` sets it from
    /// `DockyPreferences.widgetTextScale`; widgets multiply their computed
    /// font sizes by it (icons, spacing and padding stay as they are).
    // Spelled out instead of `@Entry` so the app also builds with the
    // Command Line Tools toolchain, which lacks the SwiftUI macro plugin.
    var widgetTextScale: CGFloat {
        get { self[WidgetTextScaleKey.self] }
        set { self[WidgetTextScaleKey.self] = newValue }
    }
}
