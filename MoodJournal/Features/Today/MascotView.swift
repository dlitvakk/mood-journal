import UIKit

final class MascotView: UIView {
    private let stage = CALayer()
    private let motion = CALayer()
    private let breathing = CALayer()
    private let base = CALayer()
    private let openEyes = CALayer()
    private let closedEyes = CALayer()
    private let mouth = CAShapeLayer()
    private let mouthDetails = CALayer()

    private let reduceMotion: () -> Bool
    private let blinkInterval: () -> TimeInterval
    private var blinkTimer: Timer?
    private var eyesClosed = false
    private var sceneIsActive = false
    private var isVisible = true
    private var displayedMood: Mood?

    init(
        reduceMotion: @escaping () -> Bool = { UIAccessibility.isReduceMotionEnabled },
        blinkInterval: @escaping () -> TimeInterval = { Double.random(in: 3...6) }
    ) {
        self.reduceMotion = reduceMotion
        self.blinkInterval = blinkInterval
        super.init(frame: .zero)

        isAccessibilityElement = true
        accessibilityIdentifier = "today.mascot"
        accessibilityTraits = .image
        isUserInteractionEnabled = false

        layer.addSublayer(stage)
        stage.bounds = artworkBounds
        add(motion, to: stage)
        add(breathing, to: motion)
        for part in [base, openEyes, closedEyes, mouth, mouthDetails] {
            add(part, to: breathing)
        }
        render(mood: nil, animated: false)
        setEyesClosed(false)

        let notifications = NotificationCenter.default
        notifications.addObserver(self, selector: #selector(reduceMotionDidChange),
                                  name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
        notifications.addObserver(self, selector: #selector(sceneDidActivate(_:)),
                                  name: UIScene.didActivateNotification, object: nil)
        notifications.addObserver(self, selector: #selector(sceneWillDeactivate(_:)),
                                  name: UIScene.willDeactivateNotification, object: nil)
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (view: MascotView, _) in
            view.render(mood: view.displayedMood, animated: false)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    deinit {
        blinkTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = MascotArtwork.size
        let scale = min(bounds.width / size.width, bounds.height / size.height)
        withoutImplicitAnimations {
            stage.position = CGPoint(x: bounds.midX, y: bounds.midY)
            stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        sceneIsActive = window?.windowScene?.activationState == .foregroundActive
        updateMotion()
    }

    func setVisible(_ visible: Bool) {
        isVisible = visible
        updateMotion()
    }

    func preview(mood: Mood?) {
        motion.removeAnimation(forKey: "reaction")
        render(mood: mood, animated: false)
    }

    func apply(_ state: MascotState, animated: Bool) {
        let shouldAnimate = animated && canAnimate
        accessibilityLabel = state.phrase
        if displayedMood != state.mood {
            render(mood: state.mood, animated: shouldAnimate)
        } else if !shouldAnimate {
            mouth.removeAnimation(forKey: "expression")
            mouthDetails.removeAnimation(forKey: "expression")
        }
        motion.removeAnimation(forKey: "reaction")
        if shouldAnimate, let reaction = reaction(for: state.animation) {
            motion.add(reaction, forKey: "reaction")
        }
        updateMotion()
    }

    private var artworkBounds: CGRect {
        CGRect(origin: .zero, size: MascotArtwork.size)
    }

    private var canAnimate: Bool {
        isVisible && sceneIsActive && window != nil && !reduceMotion()
    }

    private func render(mood: Mood?, animated: Bool) {
        let drawing = MascotArtwork.drawing(for: mood)
        let style = traitCollection.userInterfaceStyle
        let oldMouth = mouth.presentation()?.path ?? mouth.path
        let oldHasDetails = !(mouthDetails.sublayers ?? []).isEmpty
        displayedMood = mood
        mouth.removeAnimation(forKey: "expression")
        mouthDetails.removeAnimation(forKey: "expression")

        withoutImplicitAnimations {
            base.sublayers = drawing.base.map { makeLayer(for: $0, style: style) }
            openEyes.sublayers = drawing.eyes.map { makeLayer(for: $0, style: style) }
            closedEyes.sublayers = drawing.closedEyes.map { makeLayer(for: $0, style: style) }
            mouth.path = drawing.mouth.path
            apply(drawing.mouth.stroke, to: mouth)
            mouth.fillColor = nil
            mouthDetails.sublayers = drawing.mouthDetails.map { makeLayer(for: $0, style: style) }
        }
        if animated, let oldMouth {
            let change = CABasicAnimation(keyPath: "path")
            change.fromValue = oldMouth
            change.toValue = drawing.mouth.path
            change.duration = 0.22
            mouth.add(change, forKey: "expression")

            if !oldHasDetails, !drawing.mouthDetails.isEmpty {
                let reveal = CABasicAnimation(keyPath: "opacity")
                reveal.fromValue = 0
                reveal.toValue = 1
                reveal.duration = change.duration
                mouthDetails.add(reveal, forKey: "expression")
            }
        }
    }

    private func makeLayer(for vector: MascotArtwork.Vector, style: UIUserInterfaceStyle) -> CALayer {
        let shape = CAShapeLayer()
        shape.frame = artworkBounds
        shape.path = vector.path
        apply(vector.stroke, to: shape)

        switch vector.fill {
        case let .color(light, dark, opacity):
            shape.fillColor = color(style == .dark ? dark ?? light : light, opacity: opacity)
            return shape
        case let .gradient(light, dark, start, end):
            shape.fillColor = nil
            let group = CALayer()
            group.frame = artworkBounds
            let gradient = CAGradientLayer()
            gradient.frame = artworkBounds
            gradient.colors = (style == .dark ? dark ?? light : light).map { color($0) }
            gradient.locations = [0, 1]
            gradient.startPoint = unitPoint(start)
            gradient.endPoint = unitPoint(end)
            let mask = CAShapeLayer()
            mask.frame = artworkBounds
            mask.path = vector.path
            mask.fillColor = UIColor.black.cgColor
            gradient.mask = mask
            group.addSublayer(gradient)
            if vector.stroke != nil {
                group.addSublayer(shape)
            }
            return group
        case nil:
            shape.fillColor = nil
            return shape
        }
    }

    private func apply(_ stroke: MascotArtwork.Stroke?, to shape: CAShapeLayer) {
        shape.strokeColor = stroke.map { color($0.rgb) }
        shape.lineWidth = stroke?.width ?? 0
        shape.lineCap = stroke?.cap ?? .butt
        shape.lineJoin = stroke?.join ?? .miter
    }

    private func unitPoint(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x / artworkBounds.width, y: point.y / artworkBounds.height)
    }

    private func color(_ rgb: UInt32, opacity: CGFloat = 1) -> CGColor {
        UIColor(
            red: CGFloat((rgb >> 16) & 255) / 255,
            green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255,
            alpha: opacity
        ).cgColor
    }

    private func add(_ child: CALayer, to parent: CALayer) {
        child.bounds = artworkBounds
        child.position = CGPoint(x: artworkBounds.midX, y: artworkBounds.midY)
        parent.addSublayer(child)
    }

    private func updateMotion() {
        guard canAnimate else {
            blinkTimer?.invalidate()
            blinkTimer = nil
            motion.removeAnimation(forKey: "reaction")
            breathing.removeAnimation(forKey: "breathing")
            mouth.removeAnimation(forKey: "expression")
            mouthDetails.removeAnimation(forKey: "expression")
            setEyesClosed(false)
            return
        }
        if breathing.animation(forKey: "breathing") == nil {
            let breathe = CABasicAnimation(keyPath: "transform.scale")
            breathe.fromValue = 1
            breathe.toValue = 1.03
            breathe.duration = 2.4
            breathe.autoreverses = true
            breathe.repeatCount = .infinity
            breathe.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            breathing.add(breathe, forKey: "breathing")
        }
        if blinkTimer == nil {
            scheduleBlink(after: blinkInterval())
        }
    }

    private func reaction(for animation: MascotAnimation) -> CAKeyframeAnimation? {
        let keyframes: CAKeyframeAnimation
        switch animation {
        case .idle:
            return nil
        case .bounce:
            keyframes = CAKeyframeAnimation(keyPath: "transform.translation.y")
            keyframes.values = [0, -16, 0, -5, 0]
            keyframes.keyTimes = [0, 0.30, 0.57, 0.77, 1]
            keyframes.duration = 0.62
        case .shake:
            keyframes = CAKeyframeAnimation(keyPath: "transform.translation.x")
            keyframes.values = [0, -7, 6, -4, 3, 0]
            keyframes.duration = 0.52
        case .droop:
            keyframes = CAKeyframeAnimation(keyPath: "transform.translation.y")
            keyframes.values = [0, 8, 6, 0]
            keyframes.keyTimes = [0, 0.50, 0.74, 1]
            keyframes.duration = 0.9
        }
        keyframes.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        return keyframes
    }

    private func scheduleBlink(after delay: TimeInterval) {
        let timer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.advanceBlink()
            }
        }
        blinkTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func advanceBlink() {
        blinkTimer = nil
        guard canAnimate else {
            setEyesClosed(false)
            return
        }
        setEyesClosed(!eyesClosed)
        scheduleBlink(after: eyesClosed ? 0.12 : blinkInterval())
    }

    private func setEyesClosed(_ closed: Bool) {
        eyesClosed = closed
        withoutImplicitAnimations {
            openEyes.isHidden = closed
            closedEyes.isHidden = !closed
        }
    }

    private func withoutImplicitAnimations(_ updates: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        updates()
        CATransaction.commit()
    }

    @objc private func reduceMotionDidChange() {
        updateMotion()
    }

    @objc private func sceneDidActivate(_ notification: Notification) {
        guard let scene = notification.object as? UIScene, scene === window?.windowScene else { return }
        sceneIsActive = true
        updateMotion()
    }

    @objc private func sceneWillDeactivate(_ notification: Notification) {
        guard let scene = notification.object as? UIScene, scene === window?.windowScene else { return }
        sceneIsActive = false
        updateMotion()
    }
}
