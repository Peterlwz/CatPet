import SwiftUI

// MARK: - Cat state machine

enum CatState: Equatable {
    case idle
    case walking
    case sleeping
    case talking
    case dragging
    case pouncingRun
    case pouncingFall
}

// MARK: - Color palette

struct CatColors {
    static let fur = Color(red: 0.95, green: 0.61, blue: 0.27)
    static let belly = Color(red: 1.0, green: 0.88, blue: 0.68)
    static let nose = Color(red: 1.0, green: 0.71, blue: 0.76)
    static let pupil = Color(red: 0.10, green: 0.10, blue: 0.10)
    static let eyeWhite = Color.white
    static let blush = Color(red: 1.0, green: 0.75, blue: 0.75).opacity(0.5)
    static let shadow = Color.black.opacity(0.12)
}

// MARK: - Dialogue database

struct CatDialogues {
    static let quotes: [String] = [
        "你又在看电脑？真无聊。",
        "看什么看，没见过这么帅的猫吗？",
        "我饿了。给我弄点吃的。",
        "又在摸鱼？带我一起啊。",
        "你的桌面真乱……跟我学学整洁。",
        "盯——着——你——哦——",
        "又在写 BUG 了？不愧是你。",
        "我睡觉的时候别吵我。",
        "你要是跟我一样可爱就好了。",
        "这么晚还不睡？修仙呢？",
        "喵～（翻译：你挡到我晒太阳了）",
        "你确定要这么做？好吧，反正不关我的事。",
        "又在刷手机？有这时间不如摸摸我。",
        "愚蠢的人类啊……",
        "今天的心情：不想理你。",
        "你觉得我可爱就好，不需要别人理解。",
        "呼噜呼噜……别吵！",
        "你再戳我我就要生气了！",
    ]
    static func random() -> String { quotes.randomElement() ?? "喵。" }
}

// MARK: - Pounce configuration

let pounceChance: Double = 0.2
let pounceRunDuration: TimeInterval = 0.8
let pounceFallDuration: TimeInterval = 0.55
let pounceRunDistance: CGFloat = 90
let pounceFallDistanceY: CGFloat = 50
let pounceFallDistanceX: CGFloat = 30

// MARK: - ViewModel

class CatViewModel: ObservableObject {
    @Published var state: CatState = .idle
    @Published var facingLeft: Bool = false
    @Published var speechText: String = ""
    @Published var isShowingBubble: Bool = false
    @Published var walkBounce: CGFloat = 0

    // MARK: Drag internals
    private var dragStartLocation: CGPoint?
    private var dragStartOrigin: CGPoint = .zero
    private var isDraggingActive: Bool = false

    /// Whether the drag gesture has been initiated (public so gestures can check).
    var hasDragStarted: Bool { dragStartLocation != nil }

    // MARK: Walk internals
    private var walkTarget: CGPoint?
    private var walkActive: Bool = false
    private var bounceDirection: CGFloat = 1
    private var bounceTimer: Timer?

    // MARK: Pouncing internals
    private var pounceStepTimer: Timer?
    private var pouncePhaseStart: Date?
    private var pounceStartPos: CGPoint = .zero
    private var isPouncingRun: Bool = true

    // MARK: Timers
    private var idleWalkTimer: Timer?
    private var sleepTimer: Timer?
    private var speechTimer: Timer?

    private var window: NSWindow? { NSApplication.shared.windows.first }

    // MARK: - Lifecycle

    init() {
        scheduleIdleWalk()
        scheduleSleep()
    }

    deinit { invalidateAll() }

    func invalidateAll() {
        [idleWalkTimer, sleepTimer, speechTimer, bounceTimer, pounceStepTimer].forEach { $0?.invalidate() }
    }

    // MARK: - Scheduled transitions

    func scheduleIdleWalk() {
        idleWalkTimer?.invalidate()
        let delay = Double.random(in: 5...15)
        idleWalkTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self, self.state == .idle else { return }
                if Double.random(in: 0...1) < pounceChance {
                    self.startPouncing()
                } else {
                    self.startWalking()
                }
            }
        }
    }

    func scheduleSleep() {
        sleepTimer?.invalidate()
        sleepTimer = Timer.scheduledTimer(withTimeInterval: 180, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                guard self?.state == .idle else { return }
                self?.state = .sleeping
                self?.idleWalkTimer?.invalidate()
            }
        }
    }

    // MARK: - Walking

    func startWalking() {
        guard let w = window, let screen = w.screen ?? NSScreen.main else { return }
        state = .walking

        let f = screen.visibleFrame
        let ws = w.frame.size
        let minX = f.minX, maxX = f.maxX - ws.width
        let minY = f.minY, maxY = f.maxY - ws.height

        let target = CGPoint(x: .random(in: minX...maxX),
                             y: .random(in: minY...maxY))
        walkTarget = target
        facingLeft = target.x < w.frame.origin.x

        walkActive = true
        bounceDirection = 1

        bounceTimer?.invalidate()
        bounceTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
            guard let self = self, self.walkActive else { return }
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.12)) {
                    self.walkBounce = self.bounceDirection * 3
                    self.bounceDirection *= -1
                }
                self.walkStep()
            }
        }
    }

    private func walkStep() {
        guard let w = window, let target = walkTarget, walkActive else { return }
        let cur = w.frame.origin
        let dx = target.x - cur.x, dy = target.y - cur.y
        let dist = hypot(dx, dy)
        if dist < 2 { stopWalking(); return }
        let step: CGFloat = 2
        w.setFrameOrigin(CGPoint(x: cur.x + dx / dist * step,
                                 y: cur.y + dy / dist * step))
    }

    private func stopWalking() {
        walkActive = false
        bounceTimer?.invalidate()
        bounceTimer = nil
        walkTarget = nil
        withAnimation(.easeOut(duration: 0.2)) { walkBounce = 0 }
        state = .idle
        scheduleIdleWalk()
        scheduleSleep()
    }

    // MARK: - Pouncing

    func startPouncing() {
        guard let w = window else { return }
        invalidateAll()
        state = .pouncingRun
        isPouncingRun = true
        pouncePhaseStart = Date()
        pounceStartPos = w.frame.origin

        // Use current facing direction — last walk / idle direction
        // No direction change: if near an edge the tick will auto-shorten

        // Bounce during run phase
        bounceDirection = 1
        bounceTimer?.invalidate()
        bounceTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
            guard let self = self, self.state == .pouncingRun else { return }
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.12)) {
                    self.walkBounce = self.bounceDirection * 3
                    self.bounceDirection *= -1
                }
            }
        }

        // Step timer for smooth movement (≈60fps)
        pounceStepTimer?.invalidate()
        pounceStepTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async { self.pounceTick() }
        }
    }

    private func pounceTick() {
        guard let w = window, let screen = w.screen ?? NSScreen.main, let phaseStart = pouncePhaseStart else {
            finishPouncing()
            return
        }

        let elapsed = Date().timeIntervalSince(phaseStart)
        let dir: CGFloat = facingLeft ? -1 : 1
        let edge = screen.visibleFrame

        if isPouncingRun {
            // Phase A — run forward
            guard elapsed < pounceRunDuration else {
                // Transition to fall phase
                pounceStartPos = w.frame.origin
                pouncePhaseStart = Date()
                isPouncingRun = false
                state = .pouncingFall
                bounceTimer?.invalidate()
                bounceTimer = nil
                withAnimation(.easeOut(duration: 0.1)) { walkBounce = -4 }
                return
            }
            let progress = elapsed / pounceRunDuration
            // Clamp run distance to available space in current direction
            let availableX: CGFloat = dir < 0
                ? (w.frame.origin.x - edge.minX - 10)
                : (edge.maxX - w.frame.origin.x - w.frame.width - 10)
            let effectiveRun = max(min(pounceRunDistance, availableX), 5)
            let x = pounceStartPos.x + dir * effectiveRun * progress
            w.setFrameOrigin(CGPoint(x: x, y: pounceStartPos.y))
        } else {
            // Phase B — fall forward + downward
            guard elapsed < pounceFallDuration else {
                finishPouncing()
                return
            }
            let progress = elapsed / pounceFallDuration
            // Clamp fall distances to available screen space
            let availableX: CGFloat = dir < 0
                ? (pounceStartPos.x - edge.minX - 10)
                : (edge.maxX - pounceStartPos.x - w.frame.width - 10)
            let effectiveFX = max(min(pounceFallDistanceX, availableX), 0)
            let availableY = pounceStartPos.y - edge.minY - 10
            let effectiveFY = max(min(pounceFallDistanceY, availableY), 0)
            let x = pounceStartPos.x + dir * effectiveFX * progress
            let y = pounceStartPos.y - effectiveFY * progress
            w.setFrameOrigin(CGPoint(x: x, y: y))
        }
        clampToScreen()
    }

    private func finishPouncing() {
        pounceStepTimer?.invalidate()
        pounceStepTimer = nil
        pouncePhaseStart = nil
        bounceTimer?.invalidate()
        bounceTimer = nil
        withAnimation(.easeOut(duration: 0.2)) { walkBounce = 0 }
        state = .idle
        clampToScreen()
        scheduleIdleWalk()
        scheduleSleep()
    }

    // MARK: - Click → talk

    func handleClick() {
        guard state != .dragging else { return }
        stopPouncingIfNeeded()
        sleepTimer?.invalidate()
        idleWalkTimer?.invalidate()
        if state == .walking { stopWalking() }
        if state == .talking { speechTimer?.invalidate() }
        state = .talking
        showDialogue()
    }

    private func stopPouncingIfNeeded() {
        guard state == .pouncingRun || state == .pouncingFall else { return }
        pounceStepTimer?.invalidate()
        pounceStepTimer = nil
        pouncePhaseStart = nil
        bounceTimer?.invalidate()
        bounceTimer = nil
        withAnimation(.easeOut(duration: 0.1)) { walkBounce = 0 }
    }

    private func showDialogue() {
        speechText = CatDialogues.random()
        withAnimation(.easeOut(duration: 0.2)) { isShowingBubble = true }

        speechTimer?.invalidate()
        speechTimer = Timer.scheduledTimer(withTimeInterval: 4, repeats: false) { [weak self] _ in
            DispatchQueue.main.async { self?.dismissBubble() }
        }
    }

    private func dismissBubble() {
        withAnimation(.easeOut(duration: 0.2)) { isShowingBubble = false }
        speechText = ""
        speechTimer = nil
        state = .idle
        scheduleIdleWalk()
        scheduleSleep()
    }

    // MARK: - Dragging

    func beginDrag(at location: CGPoint) {
        invalidateAll()
        isShowingBubble = false
        speechText = ""
        dragStartLocation = location
        dragStartOrigin = window?.frame.origin ?? .zero
        isDraggingActive = false
    }

    func updateDrag(translation: CGSize) {
        guard dragStartLocation != nil, let w = window else { return }
        if hypot(translation.width, translation.height) > 5, !isDraggingActive {
            isDraggingActive = true
            state = .dragging
        }
        guard isDraggingActive else { return }
        w.setFrameOrigin(CGPoint(x: dragStartOrigin.x + translation.width,
                                 y: dragStartOrigin.y - translation.height))
        clampToScreen()
    }

    func endDrag() {
        let wasDragging = isDraggingActive
        dragStartLocation = nil
        isDraggingActive = false
        if wasDragging {
            clampToScreen()
            state = .idle
            scheduleIdleWalk()
            scheduleSleep()
        } else {
            handleClick()
        }
    }

    // MARK: - Bounds

    func clampToScreen() {
        guard let w = window, let screen = w.screen ?? NSScreen.main else { return }
        let f = screen.visibleFrame
        var o = w.frame.origin
        o.x = max(f.minX, min(o.x, f.maxX - w.frame.width))
        o.y = max(f.minY, min(o.y, f.maxY - w.frame.height))
        w.setFrameOrigin(o)
    }
}
