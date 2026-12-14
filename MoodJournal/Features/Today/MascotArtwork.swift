import UIKit

// Native paths and paints transcribed from the Mascot sheet v2 SVG. The cards and captions are excluded.
enum MascotArtwork {
    static let size = CGSize(width: 248, height: 224)

    struct Drawing {
        let base: [Vector]
        let eyes: [Vector]
        let closedEyes: [Vector]
        let mouth: Vector
        let mouthDetails: [Vector]
    }

    enum Fill {
        case color(UInt32, dark: UInt32? = nil, opacity: CGFloat = 1)
        case gradient([UInt32], dark: [UInt32]? = nil, start: CGPoint, end: CGPoint)
    }

    struct Stroke {
        let rgb: UInt32
        let width: CGFloat
        let cap: CAShapeLayerLineCap
        let join: CAShapeLayerLineJoin

        init(_ rgb: UInt32, width: CGFloat, cap: CAShapeLayerLineCap = .butt, join: CAShapeLayerLineJoin = .miter) {
            self.rgb = rgb
            self.width = width
            self.cap = cap
            self.join = join
        }
    }

    struct Vector {
        let path: CGPath
        let fill: Fill?
        let stroke: Stroke?

        init(_ path: CGPath, fill: Fill? = nil, stroke: Stroke? = nil) {
            self.path = path
            self.fill = fill
            self.stroke = stroke
        }
    }

    static func drawing(for mood: Mood?) -> Drawing {
        switch mood {
        case nil: return neutral
        case .awful: return awful
        case .bad: return bad
        case .okay: return okay
        case .good: return good
        case .great: return great
        }
    }

    private enum Segment {
        case line(CGFloat, CGFloat)
        case curve(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
        case close
    }

    private static func path(_ x: CGFloat, _ y: CGFloat, _ segments: Segment...) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: x, y: y))
        for segment in segments {
            switch segment {
            case let .line(x, y):
                path.addLine(to: CGPoint(x: x, y: y))
            case let .curve(x1, y1, x2, y2, x, y):
                path.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: x1, y: y1), control2: CGPoint(x: x2, y: y2))
            case .close:
                path.closeSubpath()
            }
        }
        return path
    }

    private static let vector1 = path(76, 162,
        .curve(66.983, 162, 58.335, 158.418, 51.958, 152.042),
        .curve(45.582, 145.665, 42, 137.017, 42, 128),
        .curve(42, 118.983, 45.582, 110.335, 51.958, 103.958),
        .curve(58.335, 97.582, 66.983, 94, 76, 94),
        .curve(76.368, 83.268, 80.648, 73.041, 88.033, 65.246),
        .curve(95.418, 57.451, 105.399, 52.626, 116.095, 51.679),
        .curve(126.791, 50.732, 137.465, 53.73, 146.104, 60.107),
        .curve(154.744, 66.483, 160.753, 75.8, 163, 86.3),
        .curve(168.14, 85.651, 173.359, 86.06, 178.335, 87.502),
        .curve(183.311, 88.944, 187.94, 91.388, 191.937, 94.685),
        .curve(195.934, 97.981, 199.215, 102.06, 201.578, 106.671),
        .curve(203.94, 111.281, 205.335, 116.327, 205.677, 121.496),
        .curve(206.018, 126.666, 205.299, 131.851, 203.563, 136.732),
        .curve(201.827, 141.614, 199.112, 146.089, 195.583, 149.882),
        .curve(192.054, 153.676, 187.787, 156.708, 183.044, 158.791),
        .curve(178.3, 160.875, 173.181, 161.967, 168, 162),
        .line(76, 162),
        .close
    )
    private static let vector2 = path(102.817, 79.298,
        .curve(109.156, 75.927, 113.034, 70.823, 111.478, 67.897),
        .curve(109.923, 64.971, 103.522, 65.332, 97.183, 68.702),
        .curve(90.844, 72.073, 86.966, 77.177, 88.522, 80.103),
        .curve(90.077, 83.029, 96.478, 82.668, 102.817, 79.298),
        .close
    )
    private static let vector3 = path(88, 140.5,
        .curve(92.418, 140.5, 96, 138.038, 96, 135),
        .curve(96, 131.962, 92.418, 129.5, 88, 129.5),
        .curve(83.582, 129.5, 80, 131.962, 80, 135),
        .curve(80, 138.038, 83.582, 140.5, 88, 140.5),
        .close
    )
    private static let vector4 = path(160, 140.5,
        .curve(164.418, 140.5, 168, 138.038, 168, 135),
        .curve(168, 131.962, 164.418, 129.5, 160, 129.5),
        .curve(155.582, 129.5, 152, 131.962, 152, 135),
        .curve(152, 138.038, 155.582, 140.5, 160, 140.5),
        .close
    )
    private static let vector5 = path(104, 126,
        .curve(107.59, 126, 110.5, 122.418, 110.5, 118),
        .curve(110.5, 113.582, 107.59, 110, 104, 110),
        .curve(100.41, 110, 97.5, 113.582, 97.5, 118),
        .curve(97.5, 122.418, 100.41, 126, 104, 126),
        .close
    )
    private static let vector6 = path(144, 126,
        .curve(147.59, 126, 150.5, 122.418, 150.5, 118),
        .curve(150.5, 113.582, 147.59, 110, 144, 110),
        .curve(140.41, 110, 137.5, 113.582, 137.5, 118),
        .curve(137.5, 122.418, 140.41, 126, 144, 126),
        .close
    )
    private static let vector7 = path(102, 116.4,
        .curve(103.326, 116.4, 104.4, 115.325, 104.4, 114),
        .curve(104.4, 112.675, 103.326, 111.6, 102, 111.6),
        .curve(100.675, 111.6, 99.6, 112.675, 99.6, 114),
        .curve(99.6, 115.325, 100.675, 116.4, 102, 116.4),
        .close
    )
    private static let vector8 = path(142, 116.4,
        .curve(143.326, 116.4, 144.4, 115.325, 144.4, 114),
        .curve(144.4, 112.675, 143.326, 111.6, 142, 111.6),
        .curve(140.675, 111.6, 139.6, 112.675, 139.6, 114),
        .curve(139.6, 115.325, 140.675, 116.4, 142, 116.4),
        .close
    )
    private static let vector9 = path(106, 123.2,
        .curve(106.663, 123.2, 107.2, 122.663, 107.2, 122),
        .curve(107.2, 121.337, 106.663, 120.8, 106, 120.8),
        .curve(105.337, 120.8, 104.8, 121.337, 104.8, 122),
        .curve(104.8, 122.663, 105.337, 123.2, 106, 123.2),
        .close
    )
    private static let vector10 = path(146, 123.2,
        .curve(146.663, 123.2, 147.2, 122.663, 147.2, 122),
        .curve(147.2, 121.337, 146.663, 120.8, 146, 120.8),
        .curve(145.337, 120.8, 144.8, 121.337, 144.8, 122),
        .curve(144.8, 122.663, 145.337, 123.2, 146, 123.2),
        .close
    )
    private static let vector11 = path(96, 119, .curve(101.333, 122.33, 106.667, 122.33, 112, 119))
    private static let vector12 = path(136, 119, .curve(141.333, 122.33, 146.667, 122.33, 152, 119))
    private static let vector13 = path(116, 137, .curve(121.333, 141, 126.667, 141, 132, 137))
    private static let vector14 = path(130, 146,
        .line(110, 180),
        .line(124, 180),
        .line(116, 208),
        .line(146, 170),
        .line(131, 170),
        .line(142, 146),
        .line(130, 146),
        .close
    )
    private static let vector15 = path(66, 174, .curve(72, 182, 72, 189, 66, 189), .curve(60, 189, 60, 182, 66, 174), .close)
    private static let vector16 = path(88, 186, .curve(94, 194, 94, 201, 88, 201), .curve(82, 201, 82, 194, 88, 186), .close)
    private static let vector17 = path(168, 176, .curve(174, 184, 174, 191, 168, 191), .curve(162, 191, 162, 184, 168, 176), .close)
    private static let vector18 = path(190, 168, .curve(196, 176, 196, 183, 190, 183), .curve(184, 183, 184, 176, 190, 168), .close)
    private static let vector19 = path(92, 108, .line(112, 100))
    private static let vector20 = path(136, 100, .line(156, 108))
    private static let vector21 = path(98, 129, .curve(103, 135, 104, 140, 98, 141), .curve(92, 140, 93, 135, 98, 129), .close)
    private static let vector22 = path(112, 148, .curve(120, 137.333, 128, 137.333, 136, 148))
    private static let vector23 = path(131, 147.4,
        .line(117, 171.2),
        .line(126.8, 171.2),
        .line(121.2, 190.8),
        .line(142.2, 164.2),
        .line(131.7, 164.2),
        .line(139.4, 147.4),
        .line(131, 147.4),
        .close
    )
    private static let vector24 = path(115, 145, .curve(121, 139.667, 127, 139.667, 133, 145))
    private static let vector25 = path(76, 162,
        .curve(66.983, 162, 58.335, 158.418, 51.958, 152.042),
        .curve(45.582, 145.665, 42, 137.017, 42, 128),
        .curve(42, 118.983, 45.582, 110.335, 51.958, 103.958),
        .curve(58.335, 97.582, 66.983, 94, 76, 94),
        .curve(76.368, 83.268, 80.648, 73.041, 88.033, 65.246),
        .curve(95.418, 57.451, 105.399, 52.626, 116.095, 51.679),
        .curve(126.79, 50.732, 137.46, 53.73, 146.1, 60.107),
        .curve(154.74, 66.483, 160.75, 75.8, 163, 86.3),
        .curve(168.14, 85.651, 173.36, 86.06, 178.33, 87.502),
        .curve(183.31, 88.944, 187.94, 91.388, 191.94, 94.685),
        .curve(195.93, 97.981, 199.21, 102.06, 201.58, 106.671),
        .curve(203.94, 111.281, 205.34, 116.327, 205.68, 121.496),
        .curve(206.02, 126.666, 205.3, 131.851, 203.56, 136.732),
        .curve(201.83, 141.614, 199.11, 146.089, 195.58, 149.882),
        .curve(192.05, 153.676, 187.79, 156.708, 183.04, 158.791),
        .curve(178.3, 160.875, 173.18, 161.967, 168, 162),
        .line(76, 162),
        .close
    )
    private static let vector26 = path(142, 116.4,
        .curve(143.33, 116.4, 144.4, 115.325, 144.4, 114),
        .curve(144.4, 112.675, 143.33, 111.6, 142, 111.6),
        .curve(140.67, 111.6, 139.6, 112.675, 139.6, 114),
        .curve(139.6, 115.325, 140.67, 116.4, 142, 116.4),
        .close
    )
    private static let vector27 = path(117, 140, .curve(121.667, 140, 126.333, 140, 131, 140))
    private static let vector28 = path(209, 68, .line(216, 68))
    private static let vector29 = path(201.1, 87.1, .line(206, 92))
    private static let vector30 = path(182, 95, .line(182, 102))
    private static let vector31 = path(162.9, 87.1, .line(158, 92))
    private static let vector32 = path(155, 68, .line(148, 68))
    private static let vector33 = path(162.9, 48.9, .line(158, 44))
    private static let vector34 = path(182, 41, .line(182, 34))
    private static let vector35 = path(201.1, 48.9, .line(206, 44))
    private static let vector36 = path(182, 88,
        .curve(193.05, 88, 202, 79.046, 202, 68),
        .curve(202, 56.954, 193.05, 48, 182, 48),
        .curve(170.95, 48, 162, 56.954, 162, 68),
        .curve(162, 79.046, 170.95, 88, 182, 88),
        .close
    )
    private static let vector37 = path(76, 162,
        .curve(66.98, 162, 58.33, 158.418, 51.96, 152.042),
        .curve(45.58, 145.665, 42, 137.017, 42, 128),
        .curve(42, 118.983, 45.58, 110.335, 51.96, 103.958),
        .curve(58.33, 97.582, 66.98, 94, 76, 94),
        .curve(76.37, 83.268, 80.65, 73.041, 88.03, 65.246),
        .curve(95.42, 57.451, 105.4, 52.626, 116.1, 51.679),
        .curve(126.79, 50.732, 137.46, 53.73, 146.1, 60.107),
        .curve(154.74, 66.483, 160.75, 75.8, 163, 86.3),
        .curve(168.14, 85.651, 173.36, 86.06, 178.33, 87.502),
        .curve(183.31, 88.944, 187.94, 91.388, 191.94, 94.685),
        .curve(195.93, 97.981, 199.21, 102.06, 201.58, 106.671),
        .curve(203.94, 111.281, 205.34, 116.327, 205.68, 121.496),
        .curve(206.02, 126.666, 205.3, 131.851, 203.56, 136.732),
        .curve(201.83, 141.614, 199.11, 146.089, 195.58, 149.882),
        .curve(192.05, 153.676, 187.79, 156.708, 183.04, 158.791),
        .curve(178.3, 160.875, 173.18, 161.967, 168, 162),
        .line(76, 162),
        .close
    )
    private static let vector38 = path(50, 63,
        .curve(50, 67.667, 52.33, 70, 57, 70),
        .curve(52.33, 70, 50, 72.333, 50, 77),
        .curve(50, 72.333, 47.67, 70, 43, 70),
        .curve(47.67, 70, 50, 67.667, 50, 63),
        .close
    )
    private static let vector39 = path(112, 136, .curve(120, 144, 128, 144, 136, 136))
    private static let vector40 = path(211, 70, .line(220, 70))
    private static let vector41 = path(201.9, 91.9, .line(208.3, 98.3))
    private static let vector42 = path(180, 101, .line(180, 110))
    private static let vector43 = path(158.1, 91.9, .line(151.7, 98.3))
    private static let vector44 = path(149, 70, .line(140, 70))
    private static let vector45 = path(158.1, 48.1, .line(151.7, 41.7))
    private static let vector46 = path(180, 39, .line(180, 30))
    private static let vector47 = path(201.9, 48.1, .line(208.3, 41.7))
    private static let vector48 = path(180, 94,
        .curve(193.25, 94, 204, 83.255, 204, 70),
        .curve(204, 56.745, 193.25, 46, 180, 46),
        .curve(166.75, 46, 156, 56.745, 156, 70),
        .curve(156, 83.255, 166.75, 94, 180, 94),
        .close
    )
    private static let vector49 = path(48, 67,
        .curve(48, 73, 51, 76, 57, 76),
        .curve(51, 76, 48, 79, 48, 85),
        .curve(48, 79, 45, 76, 39, 76),
        .curve(45, 76, 48, 73, 48, 67),
        .close
    )
    private static let vector50 = path(66, 44.5,
        .curve(66, 48.167, 67.83, 50, 71.5, 50),
        .curve(67.83, 50, 66, 51.833, 66, 55.5),
        .curve(66, 51.833, 64.17, 50, 60.5, 50),
        .curve(64.17, 50, 66, 48.167, 66, 44.5),
        .close
    )
    private static let vector51 = path(216, 139,
        .curve(216, 143.667, 218.33, 146, 223, 146),
        .curve(218.33, 146, 216, 148.333, 216, 153),
        .curve(216, 148.333, 213.67, 146, 209, 146),
        .curve(213.67, 146, 216, 143.667, 216, 139),
        .close
    )
    private static let vector52 = path(96, 123, .curve(101.33, 115, 106.67, 115, 112, 123))
    private static let vector53 = path(136, 123, .curve(141.33, 115, 146.67, 115, 152, 123))
    private static let vector54 = path(110, 134, .curve(119.33, 150, 128.67, 150, 138, 134))
    private static let vector55 = path(110, 134, .curve(119.33, 150, 128.67, 150, 138, 134), .line(110, 134), .close)
    private static let vector56 = path(117, 143, .curve(121.67, 139, 126.33, 139, 131, 143), .curve(126.33, 149, 121.67, 149, 117, 143), .close)

    private static let neutral = Drawing(
        base: [
            Vector(vector1, fill: .gradient([0xEEF1F6, 0xD2D7E0], dark: [0xB7BDCD, 0x9098AF], start: CGPoint(x: 42, y: 51.507), end: CGPoint(x: 42, y: 162))),
            Vector(vector2, fill: .color(0xFFFFFF, opacity: 0.5)),
            Vector(vector3, fill: .color(0xFF9DB5, opacity: 0.55)),
            Vector(vector4, fill: .color(0xFF9DB5, opacity: 0.55))
        ],
        eyes: [
            Vector(vector5, fill: .color(0x2F2A4A)),
            Vector(vector6, fill: .color(0x2F2A4A)),
            Vector(vector7, fill: .color(0xFFFFFF)),
            Vector(vector8, fill: .color(0xFFFFFF)),
            Vector(vector9, fill: .color(0xFFFFFF, opacity: 0.8)),
            Vector(vector10, fill: .color(0xFFFFFF, opacity: 0.8))
        ],
        closedEyes: [
            Vector(vector11, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector12, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round))
        ],
        mouth: Vector(vector13, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
        mouthDetails: []
    )

    private static let awful = Drawing(
        base: [
            Vector(vector14, fill: .gradient([0xFFEC8F, 0xFFB52E], start: CGPoint(x: 110, y: 146), end: CGPoint(x: 110, y: 208)), stroke: Stroke(0xFFD04F, width: 5, join: .round)),
            Vector(vector15, fill: .color(0x8EC5F5)),
            Vector(vector16, fill: .color(0x8EC5F5)),
            Vector(vector17, fill: .color(0x8EC5F5)),
            Vector(vector18, fill: .color(0x8EC5F5)),
            Vector(vector1, fill: .gradient([0xC5C9E1, 0x848BB8], dark: [0xB0B6DE, 0x878FC6], start: CGPoint(x: 42, y: 51.507), end: CGPoint(x: 42, y: 162))),
            Vector(vector2, fill: .color(0xFFFFFF, opacity: 0.5)),
            Vector(vector19, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector20, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector21, fill: .color(0xBFE3FF))
        ],
        eyes: [
            Vector(vector5, fill: .color(0x2F2A4A)),
            Vector(vector6, fill: .color(0x2F2A4A)),
            Vector(vector7, fill: .color(0xFFFFFF)),
            Vector(vector8, fill: .color(0xFFFFFF)),
            Vector(vector9, fill: .color(0xFFFFFF, opacity: 0.8)),
            Vector(vector10, fill: .color(0xFFFFFF, opacity: 0.8))
        ],
        closedEyes: [
            Vector(vector11, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector12, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round))
        ],
        mouth: Vector(vector22, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
        mouthDetails: []
    )

    private static let bad = Drawing(
        base: [
            Vector(vector23, fill: .gradient([0xFFEC8F, 0xFFB52E], start: CGPoint(x: 117, y: 147.4), end: CGPoint(x: 117, y: 190.8)), stroke: Stroke(0xFFD04F, width: 3.5, join: .round)),
            Vector(vector1, fill: .gradient([0xD7D6EE, 0xA6A4D1], dark: [0xC3C1EE, 0xA19EDB], start: CGPoint(x: 42, y: 51.507), end: CGPoint(x: 42, y: 162))),
            Vector(vector2, fill: .color(0xFFFFFF, opacity: 0.5))
        ],
        eyes: [
            Vector(vector5, fill: .color(0x2F2A4A)),
            Vector(vector6, fill: .color(0x2F2A4A)),
            Vector(vector7, fill: .color(0xFFFFFF)),
            Vector(vector8, fill: .color(0xFFFFFF)),
            Vector(vector9, fill: .color(0xFFFFFF, opacity: 0.8)),
            Vector(vector10, fill: .color(0xFFFFFF, opacity: 0.8))
        ],
        closedEyes: [
            Vector(vector11, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector12, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round))
        ],
        mouth: Vector(vector24, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
        mouthDetails: []
    )

    private static let okay = Drawing(
        base: [
            Vector(vector25, fill: .gradient([0xDFECF9, 0xB5CEE6], dark: [0xAFCFEE, 0x86B2DB], start: CGPoint(x: 42, y: 51.507), end: CGPoint(x: 42, y: 162))),
            Vector(vector2, fill: .color(0xFFFFFF, opacity: 0.5)),
            Vector(vector3, fill: .color(0xFF9DB5, opacity: 0.55)),
            Vector(vector4, fill: .color(0xFF9DB5, opacity: 0.55))
        ],
        eyes: [
            Vector(vector5, fill: .color(0x2F2A4A)),
            Vector(vector6, fill: .color(0x2F2A4A)),
            Vector(vector7, fill: .color(0xFFFFFF)),
            Vector(vector26, fill: .color(0xFFFFFF)),
            Vector(vector9, fill: .color(0xFFFFFF, opacity: 0.8)),
            Vector(vector10, fill: .color(0xFFFFFF, opacity: 0.8))
        ],
        closedEyes: [
            Vector(vector11, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector12, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round))
        ],
        mouth: Vector(vector27, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
        mouthDetails: []
    )

    private static let good = Drawing(
        base: [
            Vector(vector28, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector29, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector30, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector31, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector32, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector33, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector34, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector35, stroke: Stroke(0xFFC247, width: 4.5, cap: .round)),
            Vector(vector36, fill: .gradient([0xFFEBA6, 0xFFBE3D], start: CGPoint(x: 162, y: 48), end: CGPoint(x: 202, y: 88))),
            Vector(vector37, fill: .gradient([0xFFEAD1, 0xF2C99B], dark: [0xF6CDA0, 0xE6AE71], start: CGPoint(x: 42, y: 51.507), end: CGPoint(x: 42, y: 162))),
            Vector(vector2, fill: .color(0xFFFFFF, opacity: 0.5)),
            Vector(vector3, fill: .color(0xFF9DB5, opacity: 0.55)),
            Vector(vector4, fill: .color(0xFF9DB5, opacity: 0.55)),
            Vector(vector38, fill: .color(0xFFFFFF, dark: 0xFFF4C2))
        ],
        eyes: [
            Vector(vector5, fill: .color(0x2F2A4A)),
            Vector(vector6, fill: .color(0x2F2A4A)),
            Vector(vector7, fill: .color(0xFFFFFF)),
            Vector(vector26, fill: .color(0xFFFFFF)),
            Vector(vector9, fill: .color(0xFFFFFF, opacity: 0.8)),
            Vector(vector10, fill: .color(0xFFFFFF, opacity: 0.8))
        ],
        closedEyes: [
            Vector(vector11, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector12, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round))
        ],
        mouth: Vector(vector39, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
        mouthDetails: []
    )

    private static let great = Drawing(
        base: [
            Vector(vector40, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector41, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector42, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector43, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector44, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector45, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector46, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector47, stroke: Stroke(0xFFC247, width: 5, cap: .round)),
            Vector(vector48, fill: .gradient([0xFFEBA6, 0xFFBE3D], start: CGPoint(x: 156, y: 46), end: CGPoint(x: 204, y: 94))),
            Vector(vector37, fill: .gradient([0xFFDAD3, 0xF2ACA0], dark: [0xF9B6B0, 0xEB8F87], start: CGPoint(x: 42, y: 51.507), end: CGPoint(x: 42, y: 162))),
            Vector(vector2, fill: .color(0xFFFFFF, opacity: 0.5)),
            Vector(vector3, fill: .color(0xFF9DB5, opacity: 0.55)),
            Vector(vector4, fill: .color(0xFF9DB5, opacity: 0.55)),
            Vector(vector49, fill: .color(0xFFFFFF, dark: 0xFFF4C2)),
            Vector(vector50, fill: .color(0xFFFFFF, dark: 0xFFF4C2)),
            Vector(vector51, fill: .color(0xFFFFFF, dark: 0xFFF4C2))
        ],
        eyes: [
            Vector(vector52, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
            Vector(vector53, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round))
        ],
        closedEyes: [
            Vector(vector11, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round)),
            Vector(vector12, stroke: Stroke(0x2F2A4A, width: 4, cap: .round, join: .round))
        ],
        mouth: Vector(vector54, stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
        mouthDetails: [
            Vector(vector55, fill: .color(0x2F2A4A), stroke: Stroke(0x2F2A4A, width: 4.2, cap: .round, join: .round)),
            Vector(vector56, fill: .color(0xFF8FA8))
        ]
    )
}
