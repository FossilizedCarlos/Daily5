import SwiftUI

struct ContentView: View {
    @Binding var baseDate: Date
    @EnvironmentObject private var store: TaskStore
    @State private var selection = 5
    @State private var showingSettings = false

    private let dayOffsets = Array(-5...5)

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.white
                .ignoresSafeArea()

            TabView(selection: $selection) {
                ForEach(dayOffsets, id: \.self) { offset in
                    DayView(dayOffset: offset, baseDate: baseDate)
                        .tag(offset + 5)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))

            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 22, weight: .regular))
                    .foregroundColor(Color.black.opacity(0.6))
            }
            .padding(.trailing, 14)
            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .environmentObject(store)
        }
        .statusBarHidden(true)
        .onChange(of: baseDate) {
            selection = 5
        }
    }
}
