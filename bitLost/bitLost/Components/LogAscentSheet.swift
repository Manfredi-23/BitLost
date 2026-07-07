import SwiftUI
import SwiftData
import UIKit

struct LogAscentSheet: View {
    let climb: Climb
    var existingAscent: Ascent?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var style: SendStyle
    @State private var attempts: Int
    @State private var notes: String
    @State private var date: Date

    private var isEditing: Bool { existingAscent != nil }

    init(climb: Climb, ascent: Ascent? = nil) {
        self.climb = climb
        self.existingAscent = ascent
        _style = State(initialValue: ascent?.sendStyle ?? .redpoint)
        _attempts = State(initialValue: ascent?.attempts ?? 1)
        _notes = State(initialValue: ascent?.notes ?? "")
        _date = State(initialValue: ascent?.date ?? .now)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.chartreuse.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 4) {
                            Text(climb.name)
                                .font(Theme.ojuju(28))
                                .foregroundStyle(Theme.mocha)
                            Text("\(climb.grade) · Block \(climb.blockNumber)")
                                .font(Theme.mono(14))
                                .foregroundStyle(Theme.mocha.opacity(0.6))
                        }
                        .padding(.top, 8)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("STYLE")
                                .font(Theme.mono(11, weight: .bold))
                                .foregroundStyle(Theme.mocha.opacity(0.5))

                            HStack(spacing: 8) {
                                ForEach(SendStyle.allCases, id: \.self) { s in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            style = s
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: s.icon)
                                                .font(.system(size: 14))
                                            Text(s.rawValue)
                                                .font(Theme.mono(13, weight: .bold))
                                        }
                                        .foregroundStyle(style == s ? Theme.chartreuse : Theme.mocha)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(style == s ? Theme.mocha : Color.clear)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(Theme.mocha, lineWidth: 1.5)
                                        )
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("ATTEMPTS")
                                .font(Theme.mono(11, weight: .bold))
                                .foregroundStyle(Theme.mocha.opacity(0.5))

                            HStack(spacing: 16) {
                                Button {
                                    if attempts > 1 { attempts -= 1 }
                                } label: {
                                    Image(systemName: "minus")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(Theme.mocha)
                                        .frame(width: 44, height: 44)
                                        .background(Circle().stroke(Theme.mocha, lineWidth: 1.5))
                                }
                                .buttonStyle(ScaleButtonStyle())
                                .accessibilityLabel("Fewer attempts")

                                Text("\(attempts)")
                                    .font(Theme.ojuju(36))
                                    .foregroundStyle(Theme.mocha)
                                    .frame(minWidth: 50)

                                Button {
                                    attempts += 1
                                } label: {
                                    Image(systemName: "plus")
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(Theme.mocha)
                                        .frame(width: 44, height: 44)
                                        .background(Circle().stroke(Theme.mocha, lineWidth: 1.5))
                                }
                                .buttonStyle(ScaleButtonStyle())
                                .accessibilityLabel("More attempts")
                                .accessibilityValue("\(attempts)")
                            }
                        }
                        .padding(.horizontal, 24)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("DATE")
                                .font(Theme.mono(11, weight: .bold))
                                .foregroundStyle(Theme.mocha.opacity(0.5))

                            DatePicker("", selection: $date, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .tint(Theme.mocha)
                        }
                        .padding(.horizontal, 24)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("NOTES")
                                .font(Theme.mono(11, weight: .bold))
                                .foregroundStyle(Theme.mocha.opacity(0.5))

                            TextField("Conditions, beta, excuses...", text: $notes, axis: .vertical)
                                .font(Theme.mono(14))
                                .foregroundStyle(Theme.mocha)
                                .lineLimit(3...6)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Theme.mocha.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal, 24)

                        Button {
                            saveAscent()
                        } label: {
                            Text(isEditing ? "UPDATE" : "LOG IT")
                                .font(Theme.ojuju(18))
                                .foregroundStyle(Theme.chartreuse)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Theme.mocha)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(ScaleButtonStyle())
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 32)
                }
            }
            .sensoryFeedback(.selection, trigger: style)
            .sensoryFeedback(.selection, trigger: attempts)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Theme.mocha)
                    }
                }
            }
        }
    }

    private func saveAscent() {
        if let existing = existingAscent {
            existing.sendStyle = style
            existing.attempts = attempts
            existing.notes = notes
            existing.date = date
        } else {
            let ascent = Ascent(date: date, style: style, attempts: attempts, notes: notes)
            ascent.climb = climb
            context.insert(ascent)
        }
        // The payoff: a send deserves a success tap, not silence. Fired
        // directly (not sensoryFeedback) so dismissal can't swallow it.
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}
