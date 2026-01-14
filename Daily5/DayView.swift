import SwiftUI
import CoreData

struct DayView: View {
    @EnvironmentObject private var store: TaskStore

    private let dayOffset: Int
    private let baseDate: Date
    private let dayStart: Date

    @FetchRequest private var tasks: FetchedResults<TaskEntity>

    @State private var selectedIndex: Int?
    @State private var draftText = ""
    @State private var bounceIndex: Int?
    @State private var bouncePhase = false
    @FocusState private var isEditorFocused: Bool

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE MMM dd yyyy"
        formatter.locale = Locale.current
        formatter.timeZone = TimeZone.current
        return formatter
    }()

    init(dayOffset: Int, baseDate: Date) {
        self.dayOffset = dayOffset
        self.baseDate = baseDate
        let calendar = Calendar.current
        let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: baseDate) ?? baseDate
        let start = calendar.startOfDay(for: dayDate)
        self.dayStart = start
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        _tasks = FetchRequest(
            sortDescriptors: [NSSortDescriptor(keyPath: \TaskEntity.taskIndex, ascending: true)],
            predicate: NSPredicate(format: "taskDate >= %@ AND taskDate < %@", start as NSDate, end as NSDate)
        )
    }

    private var slots: [TaskSlot] {
        store.slots(from: Array(tasks))
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(dayStart)
    }

    var body: some View {
        VStack(spacing: 16) {
            dateBanner

            Spacer(minLength: 10)

            editorSection

            Spacer(minLength: 10)

            circleRow
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .onChange(of: selectedIndex) {
            syncDraftText()
        }
        .onChange(of: isEditorFocused) { _, focused in
            if !focused {
                commitDraft()
            }
        }
    }

    private var dateBanner: some View {
        Text(Self.dateFormatter.string(from: dayStart))
            .font(.system(size: 28, weight: .regular, design: .rounded))
            .foregroundColor(isToday ? .white : Color(red: 17 / 255, green: 129 / 255, blue: 178 / 255))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(isToday ? Color.orange : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var editorSection: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $draftText)
                .font(.system(size: 32, weight: .light, design: .default))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 160, maxHeight: 200)
                .opacity(selectedIndex == nil ? 0.2 : 1.0)
                .disabled(selectedIndex == nil)
                .focused($isEditorFocused)
                .scrollContentBackground(.hidden)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            isEditorFocused = false
                        }
                    }
                }

            if shouldShowPlaceholder {
                Text("Add New Task")
                    .font(.system(size: 32, weight: .light, design: .default))
                    .foregroundColor(.gray)
                    .opacity(0.35)
                    .frame(maxWidth: .infinity, minHeight: 160, alignment: .top)
                    .padding(.top, 8)
            }
        }
    }

    private var circleRow: some View {
        HStack {
            ForEach(0..<5, id: \.self) { index in
                let slot = slots[index]
                VStack(spacing: 6) {
                    TaskCircleView(
                        isCompleted: slot.isCompleted,
                        isPlaceholder: slot.isPlaceholder,
                        isSelected: selectedIndex == index,
                        isBouncing: bounceIndex == index && bouncePhase
                    )
                    .onTapGesture(count: 1) {
                        handleSelect(index: index)
                    }
                    .highPriorityGesture(
                        TapGesture(count: 2).onEnded {
                            if let task = slot.task {
                                store.toggleCompletion(for: task)
                            }
                        }
                    )

                    Circle()
                        .fill(Color(red: 31 / 255, green: 141 / 255, blue: 255 / 255))
                        .frame(width: 6, height: 6)
                        .opacity(selectedIndex == index ? 1.0 : 0.35)
                }

                if index < 4 {
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var shouldShowPlaceholder: Bool {
        guard let selectedIndex else { return false }
        let slot = slots[selectedIndex]
        return slot.isPlaceholder && !isEditorFocused
    }

    private func handleSelect(index: Int) {
        if isEditorFocused {
            commitDraft()
            isEditorFocused = false
        }
        selectedIndex = index
        triggerBounce(index: index)
    }

    private func syncDraftText() {
        guard let selectedIndex else {
            draftText = ""
            return
        }
        let slot = slots[selectedIndex]
        draftText = slot.title
    }

    private func commitDraft() {
        guard let selectedIndex else { return }
        let slot = slots[selectedIndex]
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        store.saveTask(title: trimmed, for: dayStart, index: selectedIndex, existing: slot.task)
        draftText = trimmed
    }

    private func triggerBounce(index: Int) {
        bounceIndex = index
        withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
            bouncePhase = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                bouncePhase = false
            }
        }
    }
}
