import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ColorResource {

    /// The "Silver" asset catalog color resource.
    static let silver = DeveloperToolsSupport.ColorResource(name: "Silver", bundle: resourceBundle)

    /// The "customBackground" asset catalog color resource.
    static let customBackground = DeveloperToolsSupport.ColorResource(name: "customBackground", bundle: resourceBundle)

    /// The "customBlue" asset catalog color resource.
    static let customBlue = DeveloperToolsSupport.ColorResource(name: "customBlue", bundle: resourceBundle)

    /// The "customWhite" asset catalog color resource.
    static let customWhite = DeveloperToolsSupport.ColorResource(name: "customWhite", bundle: resourceBundle)

    /// The "gold" asset catalog color resource.
    static let gold = DeveloperToolsSupport.ColorResource(name: "gold", bundle: resourceBundle)

    /// The "lightGold" asset catalog color resource.
    static let lightGold = DeveloperToolsSupport.ColorResource(name: "lightGold", bundle: resourceBundle)

    /// The "metallicGold" asset catalog color resource.
    static let metallicGold = DeveloperToolsSupport.ColorResource(name: "metallicGold", bundle: resourceBundle)

    /// The "suggestionPurple" asset catalog color resource.
    static let suggestionPurple = DeveloperToolsSupport.ColorResource(name: "suggestionPurple", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "Noir" asset catalog image resource.
    static let noir = DeveloperToolsSupport.ImageResource(name: "Noir", bundle: resourceBundle)

    /// The "kh3" asset catalog image resource.
    static let kh3 = DeveloperToolsSupport.ImageResource(name: "kh3", bundle: resourceBundle)

    /// The "logoApp" asset catalog image resource.
    static let logoApp = DeveloperToolsSupport.ImageResource(name: "logoApp", bundle: resourceBundle)

    /// The "monLogo" asset catalog image resource.
    static let monLogo = DeveloperToolsSupport.ImageResource(name: "monLogo", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// The "Silver" asset catalog color.
    static var silver: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .silver)
#else
        .init()
#endif
    }

    /// The "customBackground" asset catalog color.
    static var customBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .customBackground)
#else
        .init()
#endif
    }

    /// The "customBlue" asset catalog color.
    static var customBlue: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .customBlue)
#else
        .init()
#endif
    }

    /// The "customWhite" asset catalog color.
    static var customWhite: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .customWhite)
#else
        .init()
#endif
    }

    /// The "gold" asset catalog color.
    static var gold: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gold)
#else
        .init()
#endif
    }

    /// The "lightGold" asset catalog color.
    static var lightGold: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .lightGold)
#else
        .init()
#endif
    }

    /// The "metallicGold" asset catalog color.
    static var metallicGold: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .metallicGold)
#else
        .init()
#endif
    }

    /// The "suggestionPurple" asset catalog color.
    static var suggestionPurple: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .suggestionPurple)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// The "Silver" asset catalog color.
    static var silver: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .silver)
#else
        .init()
#endif
    }

    /// The "customBackground" asset catalog color.
    static var customBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .customBackground)
#else
        .init()
#endif
    }

    /// The "customBlue" asset catalog color.
    static var customBlue: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .customBlue)
#else
        .init()
#endif
    }

    /// The "customWhite" asset catalog color.
    static var customWhite: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .customWhite)
#else
        .init()
#endif
    }

    /// The "gold" asset catalog color.
    static var gold: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .gold)
#else
        .init()
#endif
    }

    /// The "lightGold" asset catalog color.
    static var lightGold: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .lightGold)
#else
        .init()
#endif
    }

    /// The "metallicGold" asset catalog color.
    static var metallicGold: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .metallicGold)
#else
        .init()
#endif
    }

    /// The "suggestionPurple" asset catalog color.
    static var suggestionPurple: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .suggestionPurple)
#else
        .init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    /// The "Silver" asset catalog color.
    static var silver: SwiftUI.Color { .init(.silver) }

    /// The "customBackground" asset catalog color.
    static var customBackground: SwiftUI.Color { .init(.customBackground) }

    /// The "customBlue" asset catalog color.
    static var customBlue: SwiftUI.Color { .init(.customBlue) }

    /// The "customWhite" asset catalog color.
    static var customWhite: SwiftUI.Color { .init(.customWhite) }

    /// The "gold" asset catalog color.
    static var gold: SwiftUI.Color { .init(.gold) }

    /// The "lightGold" asset catalog color.
    static var lightGold: SwiftUI.Color { .init(.lightGold) }

    /// The "metallicGold" asset catalog color.
    static var metallicGold: SwiftUI.Color { .init(.metallicGold) }

    /// The "suggestionPurple" asset catalog color.
    static var suggestionPurple: SwiftUI.Color { .init(.suggestionPurple) }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "Silver" asset catalog color.
    static var silver: SwiftUI.Color { .init(.silver) }

    /// The "customBackground" asset catalog color.
    static var customBackground: SwiftUI.Color { .init(.customBackground) }

    /// The "customBlue" asset catalog color.
    static var customBlue: SwiftUI.Color { .init(.customBlue) }

    /// The "customWhite" asset catalog color.
    static var customWhite: SwiftUI.Color { .init(.customWhite) }

    /// The "gold" asset catalog color.
    static var gold: SwiftUI.Color { .init(.gold) }

    /// The "lightGold" asset catalog color.
    static var lightGold: SwiftUI.Color { .init(.lightGold) }

    /// The "metallicGold" asset catalog color.
    static var metallicGold: SwiftUI.Color { .init(.metallicGold) }

    /// The "suggestionPurple" asset catalog color.
    static var suggestionPurple: SwiftUI.Color { .init(.suggestionPurple) }

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "Noir" asset catalog image.
    static var noir: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .noir)
#else
        .init()
#endif
    }

    /// The "kh3" asset catalog image.
    static var kh3: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .kh3)
#else
        .init()
#endif
    }

    /// The "logoApp" asset catalog image.
    static var logoApp: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .logoApp)
#else
        .init()
#endif
    }

    /// The "monLogo" asset catalog image.
    static var monLogo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .monLogo)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "Noir" asset catalog image.
    static var noir: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .noir)
#else
        .init()
#endif
    }

    /// The "kh3" asset catalog image.
    static var kh3: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .kh3)
#else
        .init()
#endif
    }

    /// The "logoApp" asset catalog image.
    static var logoApp: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .logoApp)
#else
        .init()
#endif
    }

    /// The "monLogo" asset catalog image.
    static var monLogo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .monLogo)
#else
        .init()
#endif
    }

}
#endif

// MARK: - Thinnable Asset Support -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if AppKit.NSColor(named: NSColor.Name(thinnableName), bundle: bundle) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIColor(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if bundle.image(forResource: NSImage.Name(thinnableName)) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIImage(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

