import SwiftUI
import UIKit

enum PetCompanion: String, CaseIterable, Identifiable {
    case ghost, pink, dexter, joe, axe
    var id: String { rawValue }
    var title: String {
        switch self {
        case .ghost: return "Призрак"
        case .pink: return "Розовая героиня"
        case .dexter: return "Декстер"
        case .joe: return "Джо"
        case .axe: return "Героиня с топором"
        }
    }
    var image: UIImage? {
        switch self {
        case .ghost: return GhostArtwork.image
        case .pink: return UIImage(named: "PetPink")
        case .dexter: return UIImage(named: "PetDexter")
        case .joe: return UIImage(named: "PetJoe")
        case .axe: return UIImage(named: "PetAxe")
        }
    }
}

/// Pure motion state. Cards are one-way platforms: upward jumps pass through.
struct PetExplorerMotion {
    enum Activity: Equatable { case free, climbLeft, climbRight, swing }
    var physics = PetMotion()
    var activity: Activity = .free
    var activityTime: Double = 0
    var choice = 0
    var angle: CGFloat = 0
    private var swingOrigin = CGPoint.zero

    init() {}

    mutating func release(velocity: CGVector) {
        activity = .free
        activityTime = 0
        angle = 0
        physics.velocity = velocity
    }

    mutating func step(dt: Double, area: CGRect, halfSize h: CGFloat,
                       platforms: [CGRect], gravity: CGVector,
                       autonomous: Bool, climb: Bool, swing: Bool) {
        guard dt.isFinite, dt > 0, area.width > h * 2, area.height > h * 2 else { return }
        let delta = min(dt, 1.0 / 30)
        activityTime += delta
        let left = area.minX + h, right = area.maxX - h
        let top = area.minY + h, floor = area.maxY - h
        if !autonomous && activity != .free { release(velocity: .zero) }
        if activity == .climbLeft || activity == .climbRight {
            physics.position.x = activity == .climbLeft ? left : right
            physics.position.y -= CGFloat(delta) * 90
            physics.velocity = .zero
            angle = activity == .climbLeft ? -0.22 : 0.22
            if physics.position.y <= top + 8 || activityTime > 2.4 || !climb {
                physics.position.y = max(top, physics.position.y)
                if swing { beginSwing() }
                else { release(velocity: CGVector(dx: physics.position.x < area.midX ? 190 : -190, dy: -210)) }
            }
        } else if activity == .swing {
            if !swing || activityTime > 1.8 {
                release(velocity: CGVector(dx: physics.position.x < area.midX ? 170 : -170, dy: -170))
            } else {
                angle = CGFloat(sin(activityTime * 6)) * 0.38
                physics.position.x = swingOrigin.x + sin(angle) * h * 0.45
                physics.position.y = swingOrigin.y + (1 - cos(angle)) * h * 0.45
            }
        } else {
            let before = physics.position
            physics.step(dt: delta, area: area, halfSize: h, gravity: gravity, autoJump: false)
            if physics.velocity.dy >= 0 && gravity.dy > 0 {
                let crossed = platforms.filter { rect in
                    rect.width >= h && rect.minY - h >= top && rect.minY <= area.maxY &&
                    before.y + h <= rect.minY + 2 && physics.position.y + h >= rect.minY &&
                    physics.position.x >= rect.minX + 8 && physics.position.x <= rect.maxX - 8
                }.sorted { $0.minY < $1.minY }
                if let surface = crossed.first {
                    physics.position.y = surface.minY - h
                    physics.velocity.dy = 0
                    physics.velocity.dx *= 0.88
                }
            }
            let onCard = platforms.contains { abs(physics.position.y + h - $0.minY) < 3 &&
                physics.position.x >= $0.minX + 8 && physics.position.x <= $0.maxX - 8 }
            let grounded = onCard || physics.position.y >= floor - 3
            if autonomous && climb && activityTime > 2.2 &&
                (physics.position.x <= left + 4 || physics.position.x >= right - 4) {
                activity = physics.position.x < area.midX ? .climbLeft : .climbRight
                activityTime = 0
            } else if grounded && autonomous && activityTime > 1.2 && gravity.dy > 100 {
                choice += 1
                if swing && onCard && choice % 4 == 0 { beginSwing() }
                else {
                    let targets = platforms.filter { $0.minY - h < physics.position.y - 20 &&
                        physics.position.y - ($0.minY - h) < 220 && $0.minY - h >= top }
                    let target = targets.min { abs($0.midX - physics.position.x) < abs($1.midX - physics.position.x) }
                    let dx: CGFloat
                    if let target {
                        let vy: CGFloat = -740
                        let g = max(300, gravity.dy)
                        let dy = target.minY - h - physics.position.y
                        let flight = max(0.25, (-vy + sqrt(max(0, vy * vy + 2 * g * dy))) / g)
                        dx = max(-250, min(250, (target.midX - physics.position.x) / flight))
                    } else { dx = choice % 2 == 0 ? 160 : -160 }
                    release(velocity: CGVector(dx: dx, dy: -740))
                }
            }
            if activity == .free {
                angle = grounded ? CGFloat(sin(activityTime * 3)) * 0.05 : max(-0.25, min(0.25, physics.velocity.dx / 1200))
            }
        }
        physics.position.x = max(left, min(right, physics.position.x))
        physics.position.y = max(top, min(floor, physics.position.y))
    }

    private mutating func beginSwing() {
        activity = .swing
        activityTime = 0
        swingOrigin = physics.position
        physics.velocity = .zero
    }
}

/// Invisible, non-interactive markers track actual card frames during scrolling.
struct PetPlatformMarker: UIViewRepresentable {
    func makeUIView(context: Context) -> PetPlatformView { PetPlatformView() }
    func updateUIView(_ uiView: PetPlatformView, context: Context) {}
}

final class PetPlatformView: UIView {
    static let registry = NSHashTable<PetPlatformView>.weakObjects()
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        Self.registry.add(self)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    static func surfaces(in overlay: UIView) -> [CGRect] {
        guard let window = overlay.window else { return [] }
        return registry.allObjects.compactMap { marker -> CGRect? in
            guard marker.window === window, !marker.isHidden, marker.alpha > 0.01 else { return nil }
            let rect = marker.convert(marker.bounds, to: overlay)
            guard rect.width > 40, rect.height > 25, rect.intersects(overlay.bounds) else { return nil }
            var parent = marker.superview
            while let view = parent {
                if view.isHidden || view.alpha < 0.01 { return nil }
                if view.clipsToBounds {
                    let clip = view.convert(view.bounds, to: overlay)
                    // A clipped-off top edge cannot serve as a platform.
                    if rect.minY < clip.minY || rect.minY > clip.maxY { return nil }
                }
                parent = view.superview
            }
            return rect
        }
    }
}
