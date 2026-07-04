import SwiftData
import SwiftUI

struct ContentView: View {
    @Binding var baseDate: Date
    @Query private var tasks: [DailyTask]

    @State private var dayOffset = 0
    @State private var showingSettings = false
    @GestureState private var dragOffset: CGFloat = 0

    private let calendar = Calendar.current

    init(baseDate: Binding<Date>) {
        self._baseDate = baseDate

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: baseDate.wrappedValue)
        let startOffset = DailyTaskStore.visibleDayOffsets.first ?? -5
        let endOffset = (DailyTaskStore.visibleDayOffsets.last ?? 5) + 1
        let startDay = calendar.date(byAdding: .day, value: startOffset, to: today) ?? today
        let endDay = calendar.date(byAdding: .day, value: endOffset, to: today) ?? today

        self._tasks = Query(
            filter: #Predicate<DailyTask> { task in
                task.dayStart >= startDay && task.dayStart < endDay
            },
            sort: [SortDescriptor(\DailyTask.dayStart), SortDescriptor(\DailyTask.slotIndex)]
        )
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.white
                .ignoresSafeArea()

            let dayStart = dayStart(for: dayOffset)

            DayView(
                dayStart: dayStart,
                tasks: DailyTaskStore.tasks(on: dayStart, from: tasks, calendar: calendar),
                allTasks: tasks
            )
            .id(dayOffset)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .offset(x: dragOffset)
            .contentShape(Rectangle())
            .gesture(daySwipeGesture)

            HStack(spacing: 8) {
                Button {
                    moveDay(by: -1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 36, height: 44)
                }
                .disabled(dayOffset == DailyTaskStore.visibleDayOffsets.first)

                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        dayOffset = 0
                    }
                } label: {
                    Text("Today")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(minWidth: 58)
                        .frame(height: 44)
                }
                .disabled(dayOffset == 0)

                Button {
                    moveDay(by: 1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 36, height: 44)
                }
                .disabled(dayOffset == DailyTaskStore.visibleDayOffsets.last)

                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 22, weight: .regular))
                        .frame(width: 44, height: 44)
                }
            }
            .foregroundColor(.black.opacity(0.62))
            .contentShape(Rectangle())
            .padding(.top, 6)
            .padding(.trailing, 10)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .onChange(of: baseDate) {
            dayOffset = 0
        }
        .onChange(of: todayRemainingCount) { _, count in
            DailyTaskStore.updateBadge(count: count)
        }
    }

    private var todayRemainingCount: Int {
        DailyTaskStore.remainingTodayCount(from: tasks, calendar: calendar)
    }

    private var daySwipeGesture: some Gesture {
        DragGesture(minimumDistance: 28, coordinateSpace: .local)
            .updating($dragOffset) { value, state, _ in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                let proposedOffset = dayOffset + (value.translation.width < 0 ? 1 : -1)
                guard DailyTaskStore.visibleDayOffsets.contains(proposedOffset) else {
                    state = value.translation.width * 0.18
                    return
                }
                state = value.translation.width
            }
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                guard abs(value.translation.width) > 86 else { return }
                moveDay(by: value.translation.width < 0 ? 1 : -1)
            }
    }

    private func moveDay(by delta: Int) {
        let proposedOffset = dayOffset + delta
        guard DailyTaskStore.visibleDayOffsets.contains(proposedOffset) else { return }
        withAnimation(.snappy(duration: 0.22)) {
            dayOffset = proposedOffset
        }
    }

    private func dayStart(for offset: Int) -> Date {
        let day = calendar.date(byAdding: .day, value: offset, to: baseDate) ?? baseDate
        return calendar.startOfDay(for: day)
    }
}
