import SwiftUI

extension Color {
    /// Accepts "#RRGGBB" or "#RRGGBBAA" (leading '#' optional).
    init(hex: String) {
        let raw = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        var value: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&value)

        let r, g, b, a: Double
        switch raw.count {
        case 8:
            r = Double((value >> 24) & 0xFF) / 255
            g = Double((value >> 16) & 0xFF) / 255
            b = Double((value >> 8) & 0xFF) / 255
            a = Double(value & 0xFF) / 255
        default:
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

extension ThemePalette {
    var accentColor: Color { Color(hex: accent) }
    var backgroundColor: Color { Color(hex: background) }
    var surfaceColor: Color { Color(hex: surface) }
    var onSurfaceColor: Color { Color(hex: onSurface) }
}
