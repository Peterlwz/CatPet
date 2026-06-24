import SwiftUI

// MARK: - Pet display constants

let petDisplaySize: CGFloat = 128
let windowWidth: CGFloat = 240
let windowHeight: CGFloat = 340

// MARK: - ContentView

struct ContentView: View {
    @EnvironmentObject var vm: CatViewModel

    var body: some View {
        ZStack {
            CatCharacterView()
                .frame(width: petDisplaySize, height: petDisplaySize)

            // Speech bubble floats above the cat head
            if vm.isShowingBubble {
                SpeechBubbleView(text: vm.speechText)
                    .allowsHitTesting(false)
                    .offset(y: -55)
                    .transition(.opacity.combined(with: .scale(scale: 0.85, anchor: .bottom)))
            }
        }
        .frame(width: windowWidth, height: windowHeight)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { value in
                    if !vm.hasDragStarted {
                        vm.beginDrag(at: value.location)
                    }
                    vm.updateDrag(translation: value.translation)
                }
                .onEnded { _ in
                    vm.endDrag()
                }
        )
    }
}
