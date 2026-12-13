import UIKit

extension Mood {
    var color: UIColor {
        switch self {
        case .awful: return .dynamic(light: (0.84, 0.28, 0.33), dark: (0.96, 0.42, 0.45))
        case .bad: return .dynamic(light: (0.92, 0.50, 0.25), dark: (0.98, 0.62, 0.38))
        case .okay: return .dynamic(light: (0.88, 0.70, 0.22), dark: (0.96, 0.80, 0.38))
        case .good: return .dynamic(light: (0.42, 0.72, 0.45), dark: (0.55, 0.82, 0.57))
        case .great: return .dynamic(light: (0.16, 0.64, 0.62), dark: (0.32, 0.78, 0.74))
        }
    }
}

extension UIColor {
    typealias RGB = (CGFloat, CGFloat, CGFloat)

    static func dynamic(light: RGB, dark: RGB) -> UIColor {
        UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
        }
    }
}
