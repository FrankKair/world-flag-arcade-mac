import SwiftUI

struct ContentView: View {
    @State private var game = Game()
    @State private var capitalInput = ""
    @FocusState private var capitalIsFocused: Bool

    var body: some View {
        VStack(spacing: 28) {
            header

            Spacer()

            if game.isComplete {
                completion
            } else if let round = game.currentRound {
                question(round: round)
                if game.stage == .capital {
                    capitalQuestion(round: round)
                } else if game.stage == .flag {
                    flagGrid(round: round)
                } else {
                    roundAnswer(round: round)
                }
            }

            feedback
            Spacer()
        }
        .padding(32)
        .frame(minWidth: 580, minHeight: 520)
    }

    // MARK: - Subviews

    private var completion: some View {
        VStack(spacing: 16) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 64))
                .foregroundStyle(.yellow)

            Text("You completed every round!")
                .font(.largeTitle.bold())

            Text("All \(game.totalCountries) flags and capitals correct. Well done!")
                .font(.title3)
                .foregroundStyle(.secondary)

            Button("Play Again") {
                withAnimation { game.restart() }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
    }

    private var header: some View {
        HStack {
            Label("\(game.score) / \(game.totalCountries)", systemImage: "star.fill")
                .font(.title2.bold())
                .foregroundStyle(.yellow)

            Spacer()

            Label("Best: \(game.highScore)", systemImage: "trophy.fill")
                .font(.callout)
                .foregroundStyle(.orange)
        }
    }

    private func question(round: Round) -> some View {
        VStack() {
            if game.stage != .finished {
                Text(game.stage == .capital ? "What's the capital of" : "Which flag belongs to")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Text(round.answer.name)
                .font(.largeTitle.bold())
        }
    }

    private func roundAnswer(round: Round) -> some View {
        VStack(spacing: 10) {
            Text(round.answer.flag)
                .font(.system(size: 72))
            Text("Listed capital: \(round.answer.capital)")
                .font(.title2.bold())
            if game.lastResult == .correct,
               let accepted = game.lastAcceptedCapital,
               accepted != round.answer.capital {
                Text("Your answer, \(accepted), was accepted")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func capitalQuestion(round: Round) -> some View {
        VStack(spacing: 18) {
            Text(round.answer.flag)
                .font(.system(size: 72))

            TextField("Type the capital", text: $capitalInput)
                .textFieldStyle(.roundedBorder)
                .font(.title2)
                .focused($capitalIsFocused)
                .onSubmit(submitCapital)
                .onAppear {
                    // Wait until the new field is in the window before making it first responder.
                    DispatchQueue.main.async {
                        capitalIsFocused = true
                    }
                }
                .onDisappear {
                    capitalIsFocused = false
                }

            Button("Submit Capital", action: submitCapital)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(capitalInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .frame(maxWidth: 340)
    }

    private func flagGrid(round: Round) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            ForEach(Array(round.options.enumerated()), id: \.element.id) { index, country in
                let shortcut = String(index + 1)
                Button {
                    game.submit(code: country.code)
                } label: {
                    Text(country.flag)
                        .font(.system(size: 64))
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.ultraThinMaterial)
                        )
                        .overlay(alignment: .topLeading) {
                            Text(shortcut)
                                .font(.callout.monospacedDigit().bold())
                                .foregroundStyle(.secondary)
                                .padding(10)
                        }
                }
                .buttonStyle(.plain)
                .keyboardShortcut(KeyEquivalent(Character(shortcut)), modifiers: [])
                .disabled(game.stage != .flag)
            }
        }
    }

    private var feedback: some View {
        Group {
            switch game.lastResult {
                case .correct:
                    Label("Correct!", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                case .wrong:
                    VStack(spacing: 12) {
                        Label("Wrong — score reset", systemImage: "xmark.circle.fill")
                            .foregroundStyle(.red)
                        Button("Continue", action: advanceRound)
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                            .keyboardShortcut(.defaultAction)
                    }
                case .none:
                    Text(" ")
            }
        }
        .font(.title3.bold())
        .transition(.scale.combined(with: .opacity))
    }

    // MARK: - Helpers

    private func submitCapital() {
        guard game.stage == .capital else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            game.submit(capital: capitalInput)
        }
        if game.lastResult == .correct {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                advanceRound()
            }
        }
    }

    private func advanceRound() {
        capitalInput = ""
        withAnimation { game.nextRound() }
    }
}
