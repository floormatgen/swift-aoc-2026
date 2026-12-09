import Algorithms

struct Day09: AdventDay {
  var data: String
  
  enum Trace: Character {
    /// `#` is an obstruction; no traces can pass through this tile.
    case obstruction        = "#"
    /// `.` is a damaged trace. A trace clearly was supposed to be here, but you can't tell what shape it needs to be.
    case damaged            = "."
    /// `|` is a vertical trace. It connects to the tiles above and below it.
    case vertical           = "|"
    /// `-` is a horizontal trace. It connects to its left and right.
    case horizontal         = "-"
    /// `F` connects to the tile below it and the tile to the right.
    case cornerBelowRight   = "F"
    /// `7` connects to the tile below it and the tile to the left.
    case cornerBelowLeft    = "7"
    /// `L` connects to the tile above it and the tile to the right.
    case cornerAboveRight   = "L"
    /// `J` connects to the tile above it and the tile to the left.
    case cornerAboveLeft    = "J"
    
    var canConnectLeft: Bool {
      switch self {
      case .cornerAboveLeft, .cornerBelowLeft, .horizontal, .damaged:
        return true
      case .cornerAboveRight, .cornerBelowRight, .vertical, .obstruction:
        return false
      }
    }
    
    var canConnectRight: Bool {
      switch self {
      case .cornerAboveRight, .cornerBelowRight, .horizontal, .damaged:
        return true
      case .cornerAboveLeft, .cornerBelowLeft, .vertical, .obstruction:
        return false
      }
    }
    
    var canConnectAbove: Bool {
      switch self {
      case .cornerAboveLeft, .cornerAboveRight, .vertical, .damaged:
        return true
      case .cornerBelowLeft, .cornerBelowRight, .horizontal, .obstruction:
        return false
      }
    }
    
    var canConnectBelow: Bool {
      switch self {
      case .cornerBelowLeft, .cornerBelowRight, .vertical, .damaged:
        return true
      case .cornerAboveLeft, .cornerAboveRight, .horizontal, .obstruction:
        return false
      }
    }
    
    /// The base time to print
    var timeToPrint: Int {
      switch self {
      case .vertical:
        2
      case .horizontal:
        3
      case .cornerBelowRight:
        5
      case .cornerBelowLeft:
        7
      case .cornerAboveRight:
        11
      case .cornerAboveLeft:
        13
      case .damaged, .obstruction:
        0
      }
    }
    
  }
  
  typealias Board = [[Trace]]
  
  var initialBoard: Board {
    data.split(separator: "\n").map {
      $0.map {
        Trace(rawValue: $0)!
      }
    }
  }
  
  func part1() async throws -> Int {
    let board = Day09.repairBoard(fromDamaged: initialBoard)
    let cost = Day09.calculateCost(for: board)
    return cost
  }
  
  static func repairBoard(fromDamaged board: Board) -> Board {
    var board = board
    
    let rows = board.count
    let cols = board[0].count
    assert(rows >= 3 && cols >= 3)
    
    /// Handle corners first:
    /// - We can add corner pieces if the neighboring pieces can be connected to
    /// - If neighboring pieces cannot be connected to, we can't deduce the type
    if board[0][0] == .damaged, board[0][1].canConnectLeft, board[1][0].canConnectAbove {
      board[0][0] = .cornerBelowRight
    }
    if board[0][cols - 1] == .damaged, board[0][cols - 2].canConnectRight, board[1][cols - 1].canConnectAbove {
      board[0][cols - 1] = .cornerBelowLeft
    }
    if board[rows - 1][0] == .damaged, board[rows - 1][1].canConnectLeft, board[rows - 2][0].canConnectBelow {
      board[rows - 1][0] = .cornerAboveRight
    }
    if board[rows - 1][cols - 1] == .damaged, board[rows - 1][cols - 2].canConnectRight, board[rows - 2][cols - 1].canConnectBelow {
      board[rows - 1][cols - 1] = .cornerAboveLeft
    }
    
    func canConnectLeft(_ i: Int, _ j: Int, strict: Bool = true) -> Bool {
      guard isValid(i, j - 1) else { return false }
      if strict, board[i][j - 1] == .damaged { return false }
      return board[i][j - 1].canConnectRight
    }
    
    func canConnectRight(_ i: Int, _ j: Int, strict: Bool = true) -> Bool {
      guard isValid(i, j + 1) else { return false }
      if strict, board[i][j + 1] == .damaged { return false }
      return board[i][j + 1].canConnectLeft
    }
    
    func canConnectAbove(_ i: Int, _ j: Int, strict: Bool = true) -> Bool {
      guard isValid(i - 1, j) else { return false }
      if strict, board[i - 1][j] == .damaged { return false }
      return board[i - 1][j].canConnectBelow
    }
    
    func canConnectBelow(_ i: Int, _ j: Int, strict: Bool = true) -> Bool {
      guard isValid(i + 1, j) else { return false }
      if strict, board[i + 1][j] == .damaged { return false }
      return board[i + 1][j].canConnectAbove
    }
    
    func isValid(_ i: Int, _ j: Int) -> Bool {
      return board.indices.contains(i) && board[i].indices.contains(j)
    }
    
    /// Iterate over the grid, updating traces if possible
    /// - Stop if we haven't made any changes
    var hasUpdated: Bool
    repeat {
      hasUpdated = false
      
      /// Check each cell
      for i in board.indices {
        for j in board[i].indices {
          guard board[i][j] == .damaged else { continue }
          
          // MARK: Simple cases
          
          /// Make sure we know for sure what trace to use
          /// - We cannot guess, so we ignore traces with more than one possible trace
          
          if
            (canConnectAbove(i, j) && canConnectRight(i, j)) ||
            (!canConnectBelow(i, j, strict: false) && !canConnectLeft(i, j, strict: false))
          {
            board[i][j] = .cornerAboveRight
            hasUpdated = true
          }
          
          else if
            (canConnectAbove(i, j) && canConnectLeft(i, j)) ||
            (!canConnectBelow(i, j, strict: false) && !canConnectRight(i, j, strict: false))
          {
            board[i][j] = .cornerAboveLeft
            hasUpdated = true
          }
          
          else if
            (canConnectBelow(i, j) && canConnectRight(i, j)) ||
            (!canConnectAbove(i, j, strict: false) && !canConnectLeft(i, j, strict: false))
          {
            board[i][j] = .cornerBelowRight
            hasUpdated = true
          }
          
          else if
            (canConnectBelow(i, j) && canConnectLeft(i, j)) ||
            (!canConnectAbove(i, j, strict: false) && !canConnectRight(i, j, strict: false))
          {
            board[i][j] = .cornerBelowLeft
            hasUpdated = true
          }
          
          else if
            (canConnectLeft(i, j) && canConnectRight(i, j)) ||
            (!canConnectAbove(i, j, strict: false) && !canConnectBelow(i, j, strict: false))
          {
            board[i][j] = .horizontal
            hasUpdated = true
          }
          
          else if
            (canConnectAbove(i, j) && canConnectBelow(i, j)) ||
            (!canConnectLeft(i, j, strict: false) && !canConnectRight(i, j, strict: false))
          {
            board[i][j] = .vertical
            hasUpdated = true
          }
          
        }
      }
      
    } while hasUpdated
    
    return board
  }
  
  static func calculateCost(for board: Board) -> Int {
    var cost = 0
    for (i, row) in board.enumerated() {
      for (j, cell) in row.enumerated() {
        let cellCost = cell.timeToPrint
        guard cellCost > 0 else { continue }
        cost += cellCost * (1 + i + (1000 * j))
      }
    }
    return cost
  }
  
}

extension Day09.Board {
  var gridString: String {
    self.reduce(into: "") { acc, row in
      acc += "\(row.reduce(into: "") { $0 += String($1.rawValue) })\n"
    }
  }
}
