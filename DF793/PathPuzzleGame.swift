//
//  PathPuzzleGame.swift
//  DF793
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI
import Combine

// MARK: - Path Puzzle Data Models

enum TileType: Int, CaseIterable {
    case empty = 0
    case horizontal = 1      // ─
    case vertical = 2        // │
    case cornerTL = 3        // ┌ (connects down and right)
    case cornerTR = 4        // ┐ (connects down and left)
    case cornerBL = 5        // └ (connects up and right)
    case cornerBR = 6        // ┘ (connects up and left)
    case start = 7
    case finish = 8
    
    var connections: Set<Direction> {
        switch self {
        case .empty: return []
        case .horizontal: return [.left, .right]
        case .vertical: return [.up, .down]
        case .cornerTL: return [.right, .down]
        case .cornerTR: return [.left, .down]
        case .cornerBL: return [.right, .up]
        case .cornerBR: return [.left, .up]
        case .start: return [.up, .down, .left, .right]
        case .finish: return [.up, .down, .left, .right]
        }
    }
    
    var canMove: Bool {
        switch self {
        case .start, .finish: return false
        default: return true
        }
    }
    
    var displayName: String {
        switch self {
        case .empty: return "Empty"
        case .horizontal: return "─"
        case .vertical: return "│"
        case .cornerTL: return "┌"
        case .cornerTR: return "┐"
        case .cornerBL: return "└"
        case .cornerBR: return "┘"
        case .start: return "S"
        case .finish: return "F"
        }
    }
}

enum Direction: CaseIterable {
    case up, down, left, right
    
    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }
    
    var offset: (row: Int, col: Int) {
        switch self {
        case .up: return (-1, 0)
        case .down: return (1, 0)
        case .left: return (0, -1)
        case .right: return (0, 1)
        }
    }
}

struct PathTile: Identifiable, Equatable {
    let id = UUID()
    var type: TileType
    var row: Int
    var col: Int
    var isOnPath: Bool = false
    
    static func == (lhs: PathTile, rhs: PathTile) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Path Puzzle Game Logic

class PathPuzzleGameLogic: ObservableObject {
    @Published var grid: [[PathTile]] = []
    @Published var movesUsed: Int = 0
    @Published var maxMoves: Int = 50
    @Published var isCompleted: Bool = false
    @Published var selectedTile: PathTile?
    @Published var startTime: Date = Date()
    @Published var mistakesMade: Int = 0
    
    let gridSize: Int
    let level: Int
    let difficulty: GameDifficulty
    
    private var solutionPositions: [String: TileType] = [:] // "row,col" -> TileType
    
    init(level: Int, difficulty: GameDifficulty) {
        self.level = level
        self.difficulty = difficulty
        
        // Simple grid sizes
        switch difficulty {
        case .easy:
            self.gridSize = 3
            self.maxMoves = 30
        case .normal:
            self.gridSize = 3 + min(level / 4, 1)
            self.maxMoves = 40
        case .hard:
            self.gridSize = 4
            self.maxMoves = 50
        }
        
        generateLevel()
    }
    
    func generateLevel() {
        grid = []
        solutionPositions = [:]
        movesUsed = 0
        isCompleted = false
        selectedTile = nil
        startTime = Date()
        mistakesMade = 0
        
        // Create empty grid
        for row in 0..<gridSize {
            var rowTiles: [PathTile] = []
            for col in 0..<gridSize {
                rowTiles.append(PathTile(type: .empty, row: row, col: col))
            }
            grid.append(rowTiles)
        }
        
        // Place start at top-left, finish at bottom-right
        grid[0][0].type = .start
        grid[gridSize - 1][gridSize - 1].type = .finish
        
        // Generate a simple L-shaped or straight path
        generateSimplePath()
        
        // Shuffle only a few tiles
        shufflePath()
    }
    
    private func generateSimplePath() {
        // For a 3x3 grid, create a simple path:
        // S → → 
        // ↓     
        // → → F
        
        // Path goes: right to edge, down to bottom, right to finish
        // Or simpler: just go right then down
        
        if gridSize == 3 {
            // Simple L-path for 3x3
            // Row 0: Start at (0,0), go right with horizontal tiles
            // For (0,1): connects left-right = horizontal
            grid[0][1].type = .horizontal
            solutionPositions["0,1"] = .horizontal
            
            // (0,2): connects left and down = cornerTR
            grid[0][2].type = .cornerTR
            solutionPositions["0,2"] = .cornerTR
            
            // (1,2): connects up and down = vertical
            grid[1][2].type = .vertical
            solutionPositions["1,2"] = .vertical
            
            // (2,2) is finish - already set
            
        } else if gridSize == 4 {
            // For 4x4 grid
            // S → → ┐
            //       │
            //       │
            //     → F
            
            grid[0][1].type = .horizontal
            solutionPositions["0,1"] = .horizontal
            
            grid[0][2].type = .horizontal
            solutionPositions["0,2"] = .horizontal
            
            grid[0][3].type = .cornerTR
            solutionPositions["0,3"] = .cornerTR
            
            grid[1][3].type = .vertical
            solutionPositions["1,3"] = .vertical
            
            grid[2][3].type = .cornerBR
            solutionPositions["2,3"] = .cornerBR
            
            // (3,3) is finish
        }
    }
    
    private func shufflePath() {
        // Collect path tiles (not start/finish)
        var pathTiles: [(row: Int, col: Int, type: TileType)] = []
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let tile = grid[row][col]
                if tile.type != .start && tile.type != .finish && tile.type != .empty {
                    pathTiles.append((row, col, tile.type))
                }
            }
        }
        
        // Collect empty positions
        var emptyPositions: [(Int, Int)] = []
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if grid[row][col].type == .empty {
                    emptyPositions.append((row, col))
                }
            }
        }
        
        guard !pathTiles.isEmpty && !emptyPositions.isEmpty else { return }
        
        // Number of tiles to move based on difficulty
        let tilesToMove: Int
        switch difficulty {
        case .easy:
            tilesToMove = 1  // Only move 1 tile
        case .normal:
            tilesToMove = min(2, pathTiles.count)  // Move 2 tiles
        case .hard:
            tilesToMove = min(3, pathTiles.count)  // Move 3 tiles
        }
        
        // Shuffle path tiles to random empty positions
        var shuffledPathTiles = pathTiles.shuffled()
        var shuffledEmptyPositions = emptyPositions.shuffled()
        
        for i in 0..<min(tilesToMove, shuffledEmptyPositions.count) {
            let pathTile = shuffledPathTiles[i]
            let emptyPos = shuffledEmptyPositions[i]
            
            // Move path tile to empty position
            grid[emptyPos.0][emptyPos.1].type = pathTile.type
            grid[pathTile.row][pathTile.col].type = .empty
        }
    }
    
    func selectTile(at row: Int, col: Int) {
        let tile = grid[row][col]
        
        if let selected = selectedTile {
            if selected.row == row && selected.col == col {
                // Deselect
                selectedTile = nil
            } else {
                // Try to swap
                let selectedType = grid[selected.row][selected.col].type
                let targetType = tile.type
                
                // Can swap if at least one is movable and at least one is empty or movable
                let canSwap = (selectedType.canMove || targetType.canMove) &&
                              (selectedType == .empty || selectedType.canMove) &&
                              (targetType == .empty || targetType.canMove)
                
                if canSwap {
                    swapTiles(from: (selected.row, selected.col), to: (row, col))
                }
                selectedTile = nil
            }
        } else {
            // Select if movable and not empty
            if tile.type.canMove && tile.type != .empty {
                selectedTile = tile
            }
        }
    }
    
    func swapTiles(from: (Int, Int), to: (Int, Int)) {
        let temp = grid[from.0][from.1].type
        grid[from.0][from.1].type = grid[to.0][to.1].type
        grid[to.0][to.1].type = temp
        
        movesUsed += 1
        
        checkPath()
    }
    
    func checkPath() {
        // Reset path highlighting
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                grid[row][col].isOnPath = false
            }
        }
        
        // BFS from start (0,0) to finish (gridSize-1, gridSize-1)
        let start = (0, 0)
        let finish = (gridSize - 1, gridSize - 1)
        
        var visited = Set<String>()
        var queue: [(row: Int, col: Int)] = [start]
        var parent: [String: (Int, Int)?] = ["\(start.0),\(start.1)": nil]
        var found = false
        
        while !queue.isEmpty && !found {
            let current = queue.removeFirst()
            let key = "\(current.row),\(current.col)"
            
            if visited.contains(key) { continue }
            visited.insert(key)
            
            if current.row == finish.0 && current.col == finish.1 {
                found = true
                break
            }
            
            let tile = grid[current.row][current.col]
            
            // Check all 4 directions
            for direction in Direction.allCases {
                // Check if current tile connects in this direction
                guard tile.type.connections.contains(direction) else { continue }
                
                let newRow = current.row + direction.offset.row
                let newCol = current.col + direction.offset.col
                
                // Bounds check
                guard newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize else { continue }
                
                let nextKey = "\(newRow),\(newCol)"
                guard !visited.contains(nextKey) else { continue }
                
                let nextTile = grid[newRow][newCol]
                
                // Check if next tile connects back to us
                if nextTile.type.connections.contains(direction.opposite) {
                    queue.append((newRow, newCol))
                    parent[nextKey] = (current.row, current.col)
                }
            }
        }
        
        if found {
            // Highlight path
            var current: (Int, Int)? = finish
            while let pos = current {
                grid[pos.0][pos.1].isOnPath = true
                let key = "\(pos.0),\(pos.1)"
                if let p = parent[key] {
                    current = p
                } else {
                    current = nil
                }
            }
            isCompleted = true
        }
    }
    
    var elapsedTime: TimeInterval {
        Date().timeIntervalSince(startTime)
    }
}

// MARK: - Path Puzzle View

struct PathPuzzleGameView: View {
    @ObservedObject var gameLogic: PathPuzzleGameLogic
    let onComplete: (TimeInterval, Bool) -> Void
    let onFail: () -> Void
    
    @State private var showingCompletion = false
    
    var body: some View {
        VStack(spacing: 20) {
            statsBar
            
            Spacer()
            
            // Hint text
            Text("Tap a tile, then tap where to move it")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(Color.appContrast.opacity(0.6))
            
            gameGrid
            
            Spacer()
            
            instructionsText
            resetButton
        }
        .onChange(of: gameLogic.movesUsed) { newValue in
            if newValue >= gameLogic.maxMoves && !gameLogic.isCompleted {
                onFail()
            }
        }
        .overlay {
            if showingCompletion {
                CompletionOverlay()
            }
        }
    }
    
    private var statsBar: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "arrow.left.arrow.right")
                    .foregroundColor(Color.appAccent)
                Text("\(gameLogic.movesUsed)/\(gameLogic.maxMoves)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            
            Spacer()
            
            TimeDisplay(startTime: gameLogic.startTime)
        }
        .padding(.horizontal)
    }
    
    private var gameGrid: some View {
        let size = gameLogic.gridSize
        return VStack(spacing: 6) {
            ForEach(0..<size, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(0..<size, id: \.self) { col in
                        tileView(row: row, col: col)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.95))
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.15), radius: 12, x: 0, y: 6)
        .padding(.horizontal, 24)
    }
    
    private func tileView(row: Int, col: Int) -> some View {
        let tile = gameLogic.grid[row][col]
        let isSelected = gameLogic.selectedTile?.row == row && gameLogic.selectedTile?.col == col
        let tileSize: CGFloat = gameLogic.gridSize == 3 ? 80 : 65
        
        return PathTileView(tile: tile, isSelected: isSelected, tileSize: tileSize)
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    gameLogic.selectTile(at: row, col: col)
                }
                
                if gameLogic.isCompleted {
                    showingCompletion = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        onComplete(gameLogic.elapsedTime, true)
                    }
                }
            }
    }
    
    private var instructionsText: some View {
        Text("Connect Start to Finish with path tiles")
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundColor(Color.appContrast.opacity(0.7))
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
    
    private var resetButton: some View {
        Button(action: {
            withAnimation {
                gameLogic.generateLevel()
            }
        }) {
            HStack {
                Image(systemName: "arrow.counterclockwise")
                Text("New Puzzle")
            }
        }
        .buttonStyle(SecondaryButtonStyle(minWidth: 150))
        .padding(.bottom, 20)
    }
}

struct PathTileView: View {
    let tile: PathTile
    let isSelected: Bool
    let tileSize: CGFloat
    
    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: 12)
                .fill(backgroundColor)
                .frame(width: tileSize, height: tileSize)
            
            // Tile content
            tileContent
                .frame(width: tileSize - 12, height: tileSize - 12)
            
            // Selection highlight
            if isSelected {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.appAccent, lineWidth: 4)
                    .frame(width: tileSize, height: tileSize)
            }
            
            // Path highlight
            if tile.isOnPath && tile.type != .start && tile.type != .finish {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appContrast.opacity(0.2))
                    .frame(width: tileSize, height: tileSize)
            }
        }
        .shadow(color: isSelected ? Color.appAccent.opacity(0.3) : Color.clear, radius: 8)
    }
    
    var backgroundColor: Color {
        switch tile.type {
        case .start: return Color.appContrast
        case .finish: return Color.appAccent
        case .empty: return Color.gray.opacity(0.15)
        default: return Color.appBackground.opacity(0.6)
        }
    }
    
    @ViewBuilder
    var tileContent: some View {
        switch tile.type {
        case .empty:
            EmptyView()
        case .horizontal:
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.appContrast)
                .frame(height: 8)
        case .vertical:
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.appContrast)
                .frame(width: 8)
        case .cornerTL:
            CornerPath(corner: .topLeft)
                .stroke(Color.appContrast, style: StrokeStyle(lineWidth: 8, lineCap: .round))
        case .cornerTR:
            CornerPath(corner: .topRight)
                .stroke(Color.appContrast, style: StrokeStyle(lineWidth: 8, lineCap: .round))
        case .cornerBL:
            CornerPath(corner: .bottomLeft)
                .stroke(Color.appContrast, style: StrokeStyle(lineWidth: 8, lineCap: .round))
        case .cornerBR:
            CornerPath(corner: .bottomRight)
                .stroke(Color.appContrast, style: StrokeStyle(lineWidth: 8, lineCap: .round))
        case .start:
            Image(systemName: "play.fill")
                .font(.system(size: tileSize * 0.35, weight: .bold))
                .foregroundColor(.white)
        case .finish:
            Image(systemName: "flag.fill")
                .font(.system(size: tileSize * 0.35, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

enum Corner {
    case topLeft, topRight, bottomLeft, bottomRight
}

struct CornerPath: Shape {
    let corner: Corner
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        
        switch corner {
        case .topLeft:
            // Connects right and down
            path.move(to: CGPoint(x: rect.maxX, y: center.y))
            path.addLine(to: center)
            path.addLine(to: CGPoint(x: center.x, y: rect.maxY))
        case .topRight:
            // Connects left and down
            path.move(to: CGPoint(x: rect.minX, y: center.y))
            path.addLine(to: center)
            path.addLine(to: CGPoint(x: center.x, y: rect.maxY))
        case .bottomLeft:
            // Connects right and up
            path.move(to: CGPoint(x: rect.maxX, y: center.y))
            path.addLine(to: center)
            path.addLine(to: CGPoint(x: center.x, y: rect.minY))
        case .bottomRight:
            // Connects left and up
            path.move(to: CGPoint(x: rect.minX, y: center.y))
            path.addLine(to: center)
            path.addLine(to: CGPoint(x: center.x, y: rect.minY))
        }
        
        return path
    }
}

struct TimeDisplay: View {
    let startTime: Date
    @State private var elapsed: TimeInterval = 0
    let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "clock.fill")
                .foregroundColor(Color.appAccent)
            Text(formatTime(elapsed))
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(Color.appContrast)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.9))
        .cornerRadius(12)
        .onReceive(timer) { _ in
            elapsed = Date().timeIntervalSince(startTime)
        }
    }
    
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

struct CompletionOverlay: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 70))
                    .foregroundColor(Color.appContrast)
                
                Text("Path Complete!")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(Color.appContrast)
            }
            .padding(44)
            .background(Color.white)
            .cornerRadius(28)
            .shadow(color: Color.black.opacity(0.2), radius: 20)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                scale = 1
                opacity = 1
            }
        }
    }
}

#Preview {
    PathPuzzleGameView(
        gameLogic: PathPuzzleGameLogic(level: 1, difficulty: .easy),
        onComplete: { _, _ in },
        onFail: {}
    )
}
