import SwiftUI
import SwiftData

struct AllClimbsListView: View {
    @Bindable var appState: AppState
    @Query var allClimbs: [Climb]
    @State private var climbToLog: Climb?

    private var regionClimbs: [Climb] {
        allClimbs.filter { $0.block?.region == appState.selectedArea.id }
    }

    var sortedClimbs: [Climb] {
        switch appState.sortOrder {
        case .alphabetical:
            return regionClimbs.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .gradeAscending:
            return regionClimbs.sorted { $0.grade.localizedCompare($1.grade) == .orderedAscending }
        case .gradeDescending:
            return regionClimbs.sorted { $0.grade.localizedCompare($1.grade) == .orderedDescending }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "All the Bitstemmie")

            HStack(spacing: 8) {
                ForEach(ClimbSortOrder.allCases, id: \.self) { order in
                    Button {
                        withAnimation {
                            appState.sortOrder = order
                        }
                    } label: {
                        Text(order.rawValue)
                            .font(Theme.mono(12, weight: appState.sortOrder == order ? .bold : .regular))
                            .foregroundStyle(appState.sortOrder == order ? Theme.chartreuse : Theme.mocha)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(appState.sortOrder == order ? Theme.mocha : Color.clear)
                            )
                            .overlay(
                                Capsule()
                                    .stroke(Theme.mocha, lineWidth: 1)
                            )
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Theme.chartreuse)

            List {
                ForEach(sortedClimbs) { climb in
                    ClimbRow(climb: climb)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparatorTint(Theme.mocha.opacity(0.3))
                        .listRowBackground(Theme.chartreuse)
                        .onTapGesture {
                            appState.selectClimb(climb)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                withAnimation {
                                    climb.isFavorite = true
                                }
                            } label: {
                                Image(systemName: "bookmark.fill")
                            }
                            .tint(Theme.mocha)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button {
                                climbToLog = climb
                            } label: {
                                Image(systemName: "checkmark")
                            }
                            .tint(Theme.mocha)
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.chartreuse)
        }
        .background(Theme.chartreuse)
        .sheet(item: $climbToLog) { climb in
            LogAscentSheet(climb: climb)
                .presentationDetents([.medium])
        }
    }
}
