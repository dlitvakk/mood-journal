import UIKit

enum Theme {
    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let chip: CGFloat = 12
        static let card: CGFloat = 20
    }

    static let accent: UIColor = .dynamic(light: (0.10, 0.52, 0.52), dark: (0.36, 0.80, 0.76))

    static let background: UIColor = .systemGroupedBackground
    static let card: UIColor = .secondarySystemGroupedBackground
}

extension UIFont {
    static func rounded(_ style: UIFont.TextStyle, weight: UIFont.Weight = .regular) -> UIFont {
        let base = UIFont.preferredFont(forTextStyle: style)
        let descriptor = UIFont.systemFont(ofSize: base.pointSize, weight: weight)
            .fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor
        return UIFontMetrics(forTextStyle: style).scaledFont(for: UIFont(descriptor: descriptor, size: base.pointSize))
    }
}
