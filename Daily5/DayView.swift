import SwiftData
import SwiftUI

struct DayView: View {
    let dayStart: Date
    let tasks: [DailyTask]
    let allTasks: [DailyTask]

    @Environment(\.modelContext) private var modelContext
    @State private var selectedIndex = 0
    @State private var draftText = ""
    @FocusState private var isEditorFocused: Bool

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE MMM dd yyyy"
        formatter.locale = Locale.current
        formatter.timeZone = TimeZone.current
        return formatter
    }()

    private var slots: [TaskSlot] {
        DailyTaskStore.slots(from: tasks)
    }

    private var selectedSlot: TaskSlot {
        slots[selectedIndex]
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(dayStart)
    }

    var body: some View {
        VStack(spacing: 18) {
            dateBanner

            editorSection
                .frame(maxHeight: isEditorFocused ? 140 : 220)

            Spacer(minLength: 0)

            circleRow
        }
        .padding(.horizontal, 20)
        .padding(.top, 62)
        .padding(.bottom, isEditorFocused ? 18 : 26)
        .onAppear {
            syncDraftText()
        }
        .onDisappear {
            commitDraft()
        }
        .onChange(of: selectedIndex) {
            syncDraftText()
        }
        .onChange(of: isEditorFocused) { _, focused in
            if !focused {
                commitDraft()
            }
        }
        .onChange(of: tasks.map(\.modifiedAt)) {
            syncDraftTextIfNeeded()
        }
    }

    private var dateBanner: some View {
        Text(Self.dateFormatter.string(from: dayStart))
            .font(.system(size: 27, weight: .regular, design: .rounded))
            .foregroundColor(isToday ? .white : Color(red: 0.067, green: 0.506, blue: 0.698))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(isToday ? Color.orange : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var editorSection: some View {
        TextField(
            "",
            text: $draftText,
            prompt: Text("Add New Task")
                .foregroundColor(Color.black.opacity(0.38)),
            axis: .vertical
        )
        .font(.system(size: 31, weight: .regular))
        .foregroundColor(Color.black.opacity(0.78))
        .multilineTextAlignment(.center)
        .textFieldStyle(.plain)
        .lineLimit(1...4)
        .frame(maxWidth: .infinity, alignment: .top)
        .focused($isEditorFocused)
        .autocorrectionDisabled()
        .textInputAutocapitalization(.sentences)
        .submitLabel(.return)
        .onSubmit {
            commitDraft()
            isEditorFocused = false
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Save") {
                    commitDraft()
                    isEditorFocused = false
                }
            }
        }
    }

    private var circleRow: some View {
        HStack {
            ForEach(slots) { slot in
                VStack(spacing: 7) {
                    TaskCircleView(
                        isCompleted: slot.isCompleted,
                        isPlaceholder: slot.isPlaceholder,
                        isSelected: selectedIndex == slot.index,
                        isDaily: slot.task?.isDaily ?? false
                    )

                    Circle()
                        .fill(Color(red: 0.122, green: 0.553, blue: 1.0))
                        .frame(width: 6, height: 6)
                        .opacity(selectedIndex == slot.index ? 1.0 : 0.42)
                }
                .frame(width: 48, height: 64)
                .contentShape(Rectangle())
                .onTapGesture {
                    handleSelect(index: slot.index, focusEditor: true)
                }
                .highPriorityGesture(TapGesture(count: 2).onEnded {
                    if let task = slot.task {
                        DailyTaskStore.toggleCompletion(for: task, context: modelContext)
                    } else {
                        handleSelect(index: slot.index, focusEditor: true)
                    }
                })
                .simultaneousGesture(dailyDragGesture(for: slot))

                if slot.index < 4 {
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func handleSelect(index: Int, focusEditor: Bool) {
        if isEditorFocused && index != selectedIndex {
            commitDraft()
        }
        selectedIndex = index
        draftText = slots[index].title
        if focusEditor {
            isEditorFocused = true
        }
    }

    private func dailyDragGesture(for slot: TaskSlot) -> some Gesture {
        LongPressGesture(minimumDuration: 0.36)
            .sequenced(before: DragGesture(minimumDistance: 12, coordinateSpace: .local))
            .onEnded { value in
                guard case let .second(true, drag?) = value else { return }
                guard drag.translation.height < -36, abs(drag.translation.height) > abs(drag.translation.width) else { return }
                toggleDaily(for: slot)
            }
    }

    private func toggleDaily(for slot: TaskSlot) {
        if isEditorFocused {
            commitDraft()
        }

        let task = slot.task ?? taskFromSelectedDraft(for: slot)
        guard let task else {
            handleSelect(index: slot.index, focusEditor: true)
            return
        }

        DailyTaskStore.toggleDailyForward(for: task, allTasks: allTasks, context: modelContext)
    }

    private func taskFromSelectedDraft(for slot: TaskSlot) -> DailyTask? {
        guard slot.index == selectedIndex else { return nil }
        return DailyTaskStore.saveTask(
            title: draftText,
            dayStart: dayStart,
            slotIndex: selectedIndex,
            existing: selectedSlot.task,
            context: modelContext
        )
    }

    private func syncDraftText() {
        draftText = selectedSlot.title
    }

    private func syncDraftTextIfNeeded() {
        guard !isEditorFocused else { return }
        syncDraftText()
    }

    private func commitDraft() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty && selectedSlot.task == nil {
            draftText = ""
            return
        }
        if trimmed == selectedSlot.title {
            draftText = trimmed
            return
        }
        DailyTaskStore.saveTask(
            title: trimmed,
            dayStart: dayStart,
            slotIndex: selectedIndex,
            existing: selectedSlot.task,
            context: modelContext
        )
        draftText = trimmed
    }
}
