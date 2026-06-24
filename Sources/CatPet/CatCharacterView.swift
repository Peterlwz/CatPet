import SwiftUI
import AppKit

// MARK: - Centralised state → animation mapping

/// All animation definitions live here — one source of truth.
struct CatAnimationDef {
    let frames: [String]
    let interval: TimeInterval
}

/// Map each cat state to the sprite set and playback speed.
let catAnimations: [CatState: CatAnimationDef] = [
    .idle:         CatAnimationDef(frames: (1...8).map  { "cat_idle_\($0)" },   interval: 0.30),
    .walking:      CatAnimationDef(frames: (1...10).map { "cat_walk_\($0)" },   interval: 0.22), // run sheet, slowed
    .talking:      CatAnimationDef(frames: (1...8).map  { "cat_idle_\($0)" },   interval: 0.25),
    .sleeping:     CatAnimationDef(frames: ["cat_sleep_1"],                     interval: 1.00), // TODO: replace with real sleep sprite
    .dragging:     CatAnimationDef(frames: (1...4).map  { "cat_fall_\($0)" },   interval: 0.12),
    .pouncingRun:  CatAnimationDef(frames: (1...10).map { "cat_walk_\($0)" },   interval: 0.15), // run frames, fast
    .pouncingFall: CatAnimationDef(frames: (1...4).map  { "cat_fall_\($0)" },   interval: 0.10), // fall frames
]

// MARK: - Image cache

struct CatAssets {
    static var images: [String: NSImage] = [:]

    static func preload() {
        let names = (1...8).map { "cat_idle_\($0)" }
            + (1...10).map { "cat_walk_\($0)" }
            + (1...4).map  { "cat_fall_\($0)" }
            + (1...4).map  { "cat_jump_\($0)" }
            + ["cat_sleep_1"]

        var searchPaths: [String] = []
        if let resPath = Bundle.main.resourcePath {
            searchPaths.append(resPath + "/Images")
        }
        if let execPath = CommandLine.arguments.first {
            let dir = (execPath as NSString).deletingLastPathComponent
            searchPaths.append(dir + "/../Resources/Images")
            searchPaths.append(dir + "/Resources/Images")
        }
        searchPaths.append(FileManager.default.currentDirectoryPath + "/Sources/CatPet/Resources/Images")

        for name in names {
            for p in searchPaths {
                let path = p + "/\(name).png"
                guard FileManager.default.fileExists(atPath: path),
                      let img = NSImage(contentsOfFile: path)
                else { continue }
                images[name] = img
                break
            }
        }
    }
}

// MARK: - Cat character view (sprite-based animation)

struct CatCharacterView: View {
    @EnvironmentObject var vm: CatViewModel
    @State private var frameIndex = 0
    @State private var lastFrameChange = Date()
    private let ticker = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    private var anim: CatAnimationDef {
        catAnimations[vm.state] ?? catAnimations[.idle]!
    }
    private var frameName: String {
        anim.frames[max(0, frameIndex % max(anim.frames.count, 1))]
    }

    var body: some View {
        ZStack {
            if let img = CatAssets.images[frameName] {
                Image(nsImage: img)
                    .interpolation(.none)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.15))
            }

            // Zzz indicator for sleeping
            if vm.state == .sleeping {
                Text("💤")
                    .font(.system(size: 18))
                    .offset(x: 40, y: -60)
            }
        }
        .frame(width: petDisplaySize, height: petDisplaySize)
        .scaleEffect(x: vm.facingLeft ? -1 : 1, y: 1, anchor: .center)
        .offset(y: (vm.state == .walking || vm.state == .pouncingRun || vm.state == .pouncingFall) ? vm.walkBounce : 0)
        .onChange(of: vm.state) { _, _ in
            frameIndex = 0
            lastFrameChange = Date()
        }
        .onReceive(ticker) { now in
            let elapsed = now.timeIntervalSince(lastFrameChange)
            if elapsed >= anim.interval {
                frameIndex += 1
                lastFrameChange = now
            }
        }
    }
}
