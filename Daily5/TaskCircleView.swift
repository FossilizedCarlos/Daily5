import SwiftUI

struct TaskCircleView: View {
    let isCompleted: Bool
    let isPlaceholder: Bool
    let isSelected: Bool
    let isBouncing: Bool

    var body: some View {
        Circle()
            .fill(isCompleted ? Color(red: 0.25, green: 0.74, blue: 0.36) : .clear)
            .overlay(
                Circle()
                    .stroke(isCompleted ? Color(red: 0.18, green: 0.62, blue: 0.30) : Color(red: 0.95, green: 0.26, blue: 0.25),
                            lineWidth: 3)
            )
            .frame(width: 44, height: 44)
            .opacity(isPlaceholder ? 0.2 : 1.0)
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .offset(y: isBouncing ? 10 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isBouncing)
    }
}
