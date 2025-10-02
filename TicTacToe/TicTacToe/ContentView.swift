//
//  ContentView.swift
//  TicTacToe
//
//  Created by Farhan Khan on 01/09/25.
//

import SwiftUI

// MARK: - Core Types

enum Player: String, CaseIterable, Equatable {
    case x = "X"
    case o = "O"
    var next: Player { self == .x ? .o : .x }
}

enum Difficulty: String, CaseIterable, Identifiable, Equatable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    var id: Self { self }
}

enum GameMode: Equatable {
    case twoPlayer
    case vsBot(Difficulty)
}

// MARK: - ContentView
struct ContentView: View {
    // Mode & Difficulty
    @State private var mode: GameMode? = nil
    @State private var selectedDifficulty: Difficulty = .easy
    
    // Board & Turn State
    @State private var board: [Player?] = Array(repeating: nil, count: 9)
    @State private var currentPlayer: Player = .x
    
    // Scoreboard
    @State private var xWins: Int = 0
    @State private var oWins: Int = 0
    @State private var draws: Int = 0
    
    // Alerts
    @State private var showResultAlert: Bool = false
    @State private var resultMessage: String = ""
    
    private let columns: [GridItem] = Array(repeating: .init(.flexible(), spacing: 8), count: 3)
    
    var body: some View {
        Group {
            if mode == nil {
                ModePickerView
            } else {
                GameBoardView
            }
        }
        .animation(.easeInOut, value: mode)
    }
    
    // MARK: - Mode Picker Screen
    private var ModePickerView: some View {
        VStack(spacing: 24) {
            Text("Tic‑Tac‑Toe")
                .font(.largeTitle).bold()
            Text("Choose a mode")
                .foregroundStyle(.secondary)
            
            VStack(spacing: 14) {
                Button {
                    startTwoPlayer()
                } label: {
                    Label("2 Player (Pass & Play)", systemImage: "person.2.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                VStack(spacing: 10) {
                    Picker("Difficulty", selection: $selectedDifficulty) {
                        ForEach(Difficulty.allCases) { d in
                            Text(d.rawValue).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Button {
                        startVsBot(difficulty: selectedDifficulty)
                    } label: {
                        Label("Play vs Bot", systemImage: "cpu.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            Text("Tip: You always start as X. In Bot mode, X = You, O = Bot.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
    
    // MARK: - Game Board Screen
    private var GameBoardView: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    mode = nil
                    fullResetScoresAndBoard()
                } label: {
                    Label("Change Mode", systemImage: "arrowshape.turn.up.left.fill")
                }
                
                Spacer()
                
                Button {
                    resetBoard(startingPlayer: .x)
                } label: {
                    Label("Play Again", systemImage: "arrow.clockwise")
                }
                .disabled(showResultAlert)
            }
            .padding(.horizontal)
            
            // Scoreboard
            HStack(spacing: 16) {
                ScorePill(title: "X Wins", value: xWins)
                ScorePill(title: "O Wins", value: oWins)
                ScorePill(title: "Draws", value: draws)
            }
            
            // Turn Indicator
            Group {
                switch mode! {
                case .twoPlayer:
                    Text("\(currentPlayer.rawValue)'s turn (2‑Player)")
                case .vsBot(let d):
                    Text(currentPlayer == .x ? "Your turn (\(d.rawValue))" : "Bot thinking… (\(d.rawValue))")
                }
            }
            .font(.headline)
            .padding(.top, 4)
            
            // Board Grid
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0..<9, id: \.self) { i in
                    CellView(mark: board[i]?.rawValue ?? "")
                        .onTapGesture { handleTap(i) }
                }
            }
            .padding(.horizontal)
            
            // Current Mode Summary / Quick Controls
            Group {
                if case .vsBot(let d) = mode! {
                    HStack(spacing: 12) {
                        Text("Difficulty:")
                        Picker("Difficulty", selection: $selectedDifficulty) {
                            ForEach(Difficulty.allCases) { d in
                                Text(d.rawValue).tag(d)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: selectedDifficulty) { newValue in
                            // If user changes difficulty mid-game, switch mode & reset the round
                            mode = .vsBot(newValue)
                            resetBoard(startingPlayer: .x)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            
            Spacer()
        }
        .alert("Game Over", isPresented: $showResultAlert) {
            Button("Play Again") { resetBoard(startingPlayer: .x) }
            Button("Change Mode") {
                mode = nil
                fullResetScoresAndBoard()
            }
        } message: {
            Text(resultMessage)
        }
    }
    
    // MARK: - UI Subviews
    private func ScorePill(title: String, value: Int) -> some View {
        VStack {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text("\(value)").font(.title3).bold()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 4)
    }
    
    private func CellView(mark: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.secondary.opacity(0.12))
                .aspectRatio(1, contentMode: .fit)
            Text(mark)
                .font(.system(size: 48, weight: .heavy, design: .rounded))
        }
    }
    
    // MARK: - Game Setup Helpers
    private func startTwoPlayer() {
        mode = .twoPlayer
        fullResetScoresAndBoard()
    }
    
    private func startVsBot(difficulty: Difficulty) {
        mode = .vsBot(difficulty)
        fullResetScoresAndBoard()
    }
    
    private func fullResetScoresAndBoard() {
        xWins = 0; oWins = 0; draws = 0
        resetBoard(startingPlayer: .x)
    }
    
    private func resetBoard(startingPlayer: Player) {
        board = Array(repeating: nil, count: 9)
        currentPlayer = startingPlayer
        showResultAlert = false
        resultMessage = ""
    }
    
    // MARK: - Tap Handling
    private func handleTap(_ index: Int) {
        guard !showResultAlert else { return }
        guard index >= 0 && index < 9 else { return }
        guard board[index] == nil else { return }
        
        switch mode! {
        case .twoPlayer:
            makeMove(index, by: currentPlayer)
            evaluateGameEndAndMaybeContinue(botTurn: false)
        case .vsBot(let difficulty):
            // Human is always X, bot is O
            guard currentPlayer == .x else { return } // wait your turn
            makeMove(index, by: .x)
            if evaluateGameEndAndMaybeContinue(botTurn: false) { return }
            
            // Bot turn (slight delay for UX)
            currentPlayer = .o
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                if let botIndex = chooseBotMove(for: difficulty) {
                    makeMove(botIndex, by: .o)
                }
                _ = evaluateGameEndAndMaybeContinue(botTurn: true)
            }
        }
    }
    
    private func makeMove(_ index: Int, by player: Player) {
        board[index] = player
    }
    
    // Returns true if the game ended
    @discardableResult
    private func evaluateGameEndAndMaybeContinue(botTurn: Bool) -> Bool {
        if let w = winner(on: board) {
            if w == .x { xWins += 1 } else { oWins += 1 }
            resultMessage = "\(w.rawValue) wins!"
            showResultAlert = true
            return true
        }
        if isDraw(board) {
            draws += 1
            resultMessage = "It's a draw!"
            showResultAlert = true
            return true
        }
        
        // Continue
        currentPlayer = currentPlayer.next
        return false
    }
    
    // MARK: - Win/Draw Utilities
    private let winningLines: [[Int]] = [
        [0,1,2],[3,4,5],[6,7,8],
        [0,3,6],[1,4,7],[2,5,8],
        [0,4,8],[2,4,6]
    ]
    
    private func winner(on b: [Player?]) -> Player? {
        for line in winningLines {
            if let p = b[line[0]], b[line[1]] == p, b[line[2]] == p { return p }
        }
        return nil
    }
    
    private func isDraw(_ b: [Player?]) -> Bool {
        return !b.contains(where: { $0 == nil }) && winner(on: b) == nil
    }
    
    private func availableMoves(_ b: [Player?]) -> [Int] {
        b.enumerated().compactMap { $0.element == nil ? $0.offset : nil }
    }
    
    // MARK: - Bot (AI)
    private func chooseBotMove(for difficulty: Difficulty) -> Int? {
        switch difficulty {
        case .easy:
            return availableMoves(board).randomElement()
        case .medium:
            // 1) Win if possible, 2) Block if needed, 3) Center, 4) Corner, 5) Random
            if let m = winningMove(for: .o, in: board) { return m }
            if let b = winningMove(for: .x, in: board) { return b }
            if board[4] == nil { return 4 }
            let corners = [0,2,6,8].filter { board[$0] == nil }
            if let c = corners.randomElement() { return c }
            return availableMoves(board).randomElement()
        case .hard:
            return bestMoveMinimax(forBot: .o)
        }
    }
    
    private func winningMove(for player: Player, in b: [Player?]) -> Int? {
        for i in availableMoves(b) {
            var copy = b
            copy[i] = player
            if winner(on: copy) == player { return i }
        }
        return nil
    }
    
    // Minimax with alpha-beta pruning
    private func bestMoveMinimax(forBot bot: Player) -> Int? {
        var alpha = -1_000
        var beta = 1_000
        let result = minimax(board: board, current: bot, bot: bot, alpha: &alpha, beta: &beta, depth: 0)
        return result.move
    }
    
    private func minimax(board b: [Player?], current: Player, bot: Player, alpha: inout Int, beta: inout Int, depth: Int) -> (score: Int, move: Int?) {
        if let w = winner(on: b) {
            if w == bot { return (10 - depth, nil) }
            else { return (depth - 10, nil) }
        }
        if isDraw(b) { return (0, nil) }
        
        let moves = availableMoves(b)
        var bestMove: Int? = nil
        
        if current == bot {
            // Maximizing player
            var bestScore = -1_000
            var a = alpha
            for m in moves {
                var next = b
                next[m] = current
                var a2 = a
                var betaCopy = beta
                let eval = minimax(board: next, current: current.next, bot: bot, alpha: &a2, beta: &betaCopy, depth: depth + 1).score
                if eval > bestScore {
                    bestScore = eval
                    bestMove = m
                }
                a = max(a, bestScore)
                if beta <= a { break } // prune
            }
            return (bestScore, bestMove)
        } else {
            // Minimizing player
            var bestScore = 1_000
            var bta = beta
            for m in moves {
                var next = b
                next[m] = current
                var alphaCopy = alpha
                var bta2 = bta
                let eval = minimax(board: next, current: current.next, bot: bot, alpha: &alphaCopy, beta: &bta2, depth: depth + 1).score
                if eval < bestScore {
                    bestScore = eval
                    bestMove = m
                }
                bta = min(bta, bestScore)
                if bta <= alpha { break } // prune
            }
            return (bestScore, bestMove)
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
