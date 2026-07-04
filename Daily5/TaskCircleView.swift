import SwiftUI

struct TaskCircleView: View {
    let isCompleted: Bool
    let isPlaceholder: Bool
    let isSelected: Bool
    let isDaily: Bool

    var body: some View {
        Circle()
            .fill(isCompleted ? Color(red: 0.25, green: 0.74, blue: 0.36) : .clear)
            .overlay(
                Circle()
                    .stroke(
                        isCompleted ? Color(red: 0.18, green: 0.62, blue: 0.30) : Color(red: 0.95, green: 0.26, blue: 0.25),
                        lineWidth: isSelected ? 4 : 3
                    )
            )
            .overlay(alignment: .topTrailing) {
                if isDaily {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 17, height: 17)
                        .background(Color(red: 0.122, green: 0.553, blue: 1.0))
                        .clipShape(Circle())
                        .offset(x: 5, y: -5)
                }
            }
            .frame(width: isSelected ? 48 : 44, height: isSelected ? 48 : 44)
            .opacity(isPlaceholder ? 0.46 : 1.0)
            .animation(.snappy(duration: 0.16), value: isSelected)
            .animation(.snappy(duration: 0.16), value: isCompleted)
            .animation(.snappy(duration: 0.16), value: isDaily)
    }
}
