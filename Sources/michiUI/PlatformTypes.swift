//
//  PlatformTypes.swift
//  michiUI
//

import SwiftUI

#if canImport(UIKit)
import UIKit
typealias PlatformFont = UIFont
typealias PlatformColor = UIColor
#elseif canImport(AppKit)
import AppKit
typealias PlatformFont = NSFont
typealias PlatformColor = NSColor
#endif

enum PlatformFontRegistry {
    static func font(named name: String, size: CGFloat) -> PlatformFont? {
        PlatformFont(name: name, size: size)
    }

    static func swiftUIFont(named name: String, size: CGFloat) -> Font? {
        guard let font = font(named: name, size: size) else { return nil }
        return Font(font)
    }

    static func isFontAvailable(named name: String) -> Bool {
        font(named: name, size: 12) != nil
    }

    /// Debug listing of installed font families whose names match a predicate.
    static func matchingFontFamilies(
        where predicate: (String, [String]) -> Bool
    ) -> [(family: String, fonts: [String])] {
        #if canImport(UIKit)
        return UIFont.familyNames.sorted().compactMap { family in
            let fonts = UIFont.fontNames(forFamilyName: family)
            guard predicate(family, fonts) else { return nil }
            return (family, fonts)
        }
        #elseif canImport(AppKit)
        let manager = NSFontManager.shared
        return manager.availableFontFamilies.sorted().compactMap { family in
            let fonts = (manager.availableMembers(ofFontFamily: family) ?? [])
                .compactMap { $0.first as? String }
            guard predicate(family, fonts) else { return nil }
            return (family, fonts)
        }
        #endif
    }
}

enum PlatformColorComponents {
    static func rgba(from color: Color) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        let platform = PlatformColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        #if canImport(AppKit) && !canImport(UIKit)
        let rgb = platform.usingColorSpace(.deviceRGB) ?? platform
        rgb.getRed(&r, green: &g, blue: &b, alpha: &a)
        #else
        platform.getRed(&r, green: &g, blue: &b, alpha: &a)
        #endif
        return (r, g, b, a)
    }
}
