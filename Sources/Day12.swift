import Algorithms
import Collections
import RegexBuilder

struct Day12: AdventDay {
  var data: String
  
  struct Position: Hashable {
    var y: Int
    var x: Int
    
    func position(after direction: Direction) -> Position {
      switch direction {
      case .up:
        Position(y: y - 1, x: x)
      case .down:
        Position(y: y + 1, x: x)
      case .left:
        Position(y: y, x: x - 1)
      case .right:
        Position(y: y, x: x + 1)
      }
    }
    
    func isValidMoveDesination(in mundaneGrid: [[Bool]]) -> Bool {
      guard mundaneGrid.isValid(self) else { return false }
      return mundaneGrid[self]
    }
    
  }
  
  enum Direction: Int, CaseIterable {
    case up     = 0
    case down   = 1
    case left   = 2
    case right  = 3
    
    static var combinations: InlineArray<6, (Direction, Direction)> {
      /// There are `6` unique edges
      ///
      /// Since the graph is undirected, we only have these combinations to go through.
      /// If the graph was directed, we would have 12 edges instead.
      return [
        (.up,   .down),
        (.up,   .left),
        (.up,   .right),
        (.down, .left),
        (.down, .right),
        (.left, .right),
      ]
    }
    
    func coordinates(edgeSize: Int) -> Position {
      assert(edgeSize % 2 == 1)
      switch self {
      case .up:
        return Position(y: 0, x: edgeSize / 2)
      case .down:
        return Position(y: edgeSize - 1, x: edgeSize / 2)
      case .left:
        return Position(y: edgeSize / 2, x: 0)
      case .right:
        return Position(y: edgeSize / 2, x: edgeSize - 1)
      }
    }
    
    func reversed() -> Direction {
      switch self {
      case .up:
        .down
      case .down:
        .up
      case .left:
        .right
      case .right:
        .left
      }
    }
    
  }
  
  struct ShortestDistances {
    /// This can actually only be 6 elements, but this increases complexity
    private var storage = InlineArray<16, Int>(repeating: .max)
    
    subscript(_ d1: Direction, _ d2: Direction) -> Int {
      get {
        assert(storage[d1.rawValue * 4 + d2.rawValue] == storage[d2.rawValue * 4 + d1.rawValue])
        return storage[d1.rawValue * 4 + d2.rawValue]
      }
      set {
        storage[d2.rawValue * 4 + d1.rawValue] = newValue
        storage[d1.rawValue * 4 + d2.rawValue] = newValue
      }
    }
    
    init() {
      /// It doesn't cost anything to go to yourself
      for d in Direction.allCases {
        storage[d.rawValue * 4 + d.rawValue] = 0
      }
    }
    
    mutating func update(_ d1: Direction, _ d2: Direction, cost: Int) {
      self[d1, d2] = min(self[d1, d2], cost)
    }
    
  }
  
  struct Room: Identifiable {
    let id: Character
    let recursiveGrid: [[Character]]
    let mundaneGrid: [[Bool]]
    
    init(id: Character, recuriveGrid: [[Character]], mundaneGrid: [[Bool]]) {
      self.id = id
      self.recursiveGrid = recuriveGrid
      self.mundaneGrid = mundaneGrid
    }
    
    private static var idRegex: some RegexComponent<(Substring, Character)> {
      Regex {
        Anchor.startOfSubject
        "Room \""
        Capture {
          One(.word)
        } transform: {
          $0.first!
        }
        "\":"
        Anchor.endOfSubject
      }
    }
    
    init<S: StringProtocol>(from string: S) where S.SubSequence == Substring {
      let components = string.split(separator: "\n\n")
      precondition(components.count == 3)
      
      // id line
      guard let id = components[0].wholeMatch(of: Self.idRegex)?.output.1 else {
        preconditionFailure("Invalid ID line: \(components[0])")
      }
      
      // Calculate the width and height
      let length = components[1].reduce(0) { $1 == "\n" ? $0 + 1 : $0 } + 1
      precondition(length % 2 == 1, "Length must be odd")
      
      
      var recursiveGrid = [[Character]](
        repeating: .init(
          repeating: "\0",
          count: length
        ),
        count: length
      )
      
      var mundaneGrid = [[Bool]](
        repeating: .init(
          repeating: false,
          count: length
        ),
        count: length
      )
      
      for (i, line) in components[1].split(separator: "\n").enumerated() {
        for (j, char) in line.enumerated() {
          recursiveGrid[i][j] = char
        }
      }
      
      for (i, line) in components[2].split(separator: "\n").enumerated() {
        for (j, char) in line.enumerated() {
          mundaneGrid[i][j] = (char == ".")
        }
      }
      
      // Check if the mundane grid is valid
      let halfLength = length / 2
      precondition(mundaneGrid[halfLength][0])
      precondition(mundaneGrid[halfLength][length - 1])
      precondition(mundaneGrid[0][halfLength])
      precondition(mundaneGrid[length - 1][halfLength])
      
      self.init(id: id, recuriveGrid: recursiveGrid, mundaneGrid: mundaneGrid)
    }
    
    var edgeSize: Int {
      // Guaranteed to be a perfect square
      mundaneGrid.count
    }
    
  }
  
  var rooms: [Room] {
    data.split(separator: "\n\n\n").map {
      Room(from: $0)
    }
  }

  func part1() async throws -> Int {
    let rooms = self.rooms
    
    // MARK: - Mundane Matrix
    
    /// We first BFS on the mundane matrix
    /// - We find the shortest path from each end and store it
    var distances = [Character : ShortestDistances]()
    distances.reserveCapacity(rooms.count)
    
    for room in rooms {
      assert(!distances.keys.contains(room.id), "Duplicate id \(room.id) detected")
      let edgeSize = room.edgeSize
      var roomDistances = ShortestDistances()
      
      /// Fill in direction combinations
      for (d1, d2) in Direction.combinations {
        let src = d1.coordinates(edgeSize: edgeSize)
        let dst = d2.coordinates(edgeSize: edgeSize)
        
        /// We assume that nodes are unreachable first
        var cost = Int.max
        
        // MARK: BFS
        
        do {
          
          struct BFSPosition: Hashable {
            let position: Position
            let cost: Int
          }
          
          var visited = Set<Position>()
          var queue = Deque<BFSPosition>()
          visited.insert(src)
          queue.append(BFSPosition(position: src, cost: 1))
          
          /// We BFS from each of the directions
          while let curr = queue.popFirst() {
            
            /// Check if we have reached the destination
            if curr.position == dst {
              cost = curr.cost
              break
            }
            
            /// Consider each **valid** direction
            for d in Direction.allCases {
              let newPosition = curr.position.position(after: d)
              guard newPosition.isValidMoveDesination(in: room.mundaneGrid), !visited.contains(newPosition) else { continue }
              visited.insert(newPosition)
              queue.append(BFSPosition(position: newPosition, cost: curr.cost + 1))
            }
            
          }
          
        }
        
        /// Set the new cost for the connection
        roomDistances[d1, d2] = cost
      }
      
      /// Save the information for each room
      distances[room.id] = roomDistances
    }
    
    assert(distances.count == rooms.count, "Not all rooms have distance information")
    
    // MARK: - Recursive pathfinding
    
    do {
      /// Fixed recursion depth, specified in the question
      let recursionDepth = 8
      
      // MARK: Dijkstra's Algorithm
      /// We use Dijkstra's algorithm in order to find the shortest path from the left to right edge.
      /// - We use the midpoint of every edge, as it is guaranteed to be the smallest
      
      struct PFPosition: Comparable {
        let position: Position
        let srcDirection: Direction
        let cost: Int
        
        @available(*, deprecated, message: "Compare positions instead")
        static func == (lhs: PFPosition, rhs: PFPosition) -> Bool {
          lhs.cost == rhs.cost
        }
        
        static func < (lhs: PFPosition, rhs: PFPosition) -> Bool {
          lhs.cost < rhs.cost
        }
        
      }
      
      struct DirectionPositionPair: Hashable {
        let position: Position
        let direction: Direction
      }
      
      // Fixed depth
      for _ in 0...recursionDepth {
        
        var currDistances = [Character : ShortestDistances]()
        currDistances.reserveCapacity(rooms.count)
        
        /// We hande each room separately
        for room in rooms {
          
          /// Convenience to access the grid
          let grid      = room.recursiveGrid
          let edgeSize  = room.edgeSize
          
          /// Save the edge coordinates
          let edgePositions = [Position : Direction](uniqueKeysWithValues:
            Direction.allCases
              .map {
                (
                  position: $0.coordinates(edgeSize: edgeSize),
                  direction: $0
                )
              }
          )
          assert(edgePositions.count == 4)
          
          /// Save each direction combination
          var shortestDistances = ShortestDistances()
          
          /// Handle each direction separately
          for srcDirection in Direction.allCases {
            let src = srcDirection.coordinates(edgeSize: room.edgeSize)
            
            /// Keep track of distances to each position
            var dist  = [DirectionPositionPair : Int]()
            var pq    = Heap<PFPosition>()
            /// We set this to `1` instead of `0`, as it takes a move to move into the grid
            dist[.init(position: src, direction: srcDirection)] = 0
            pq.insert(PFPosition(position: src, srcDirection: srcDirection, cost: 0))
            
            /// Explore each reachable node
            while let curr = pq.popMin() {
              let connections = distances[grid[curr.position]]!
              
              /// Check if we are at an edge node
              if let edgeDirection = edgePositions[curr.position] {
                
                /// Before saving the distance, we have to add the distance to the desired edge
                let finalRoom = distances[grid[curr.position]]!
                
                /// Check if the connection is possible
                let cost = connections[curr.srcDirection, edgeDirection]
                if cost != .max {
                  let finalCost = curr.cost + cost
                  
                  /// Save the cost if it is better
                  shortestDistances.update(srcDirection, edgeDirection, cost: finalCost)
                }

              }
              
              /// Consider adjacent nodes
              for d in Direction.allCases {
                
                /// Ignore the current direction
                guard curr.srcDirection != d else { continue }
                
                /// Check if the connection is possible
                let connectionCost = connections[curr.srcDirection, d]
                guard connectionCost != .max else { continue }
                
                /// Make sure we don't fall off the grid
                let newPosition = curr.position.position(after: d)
                guard room.recursiveGrid.isValid(newPosition) else { continue }
                
                /// Check if the new path is better
                /// - We do this by adding the current cost, the cost of traversing to the direction, `+ 1`
                let newCost = curr.cost + connectionCost
                let entranceDirection = d.reversed()
                let pair = DirectionPositionPair(position: newPosition, direction: entranceDirection)
                
                /// Check if the new path is better
                if newCost < (dist[pair] ?? .max) {
                  
                  /// If it is, update saved distances
                  dist[pair] = newCost
                  
                  /// Enqueue the node for exploration
                  pq.insert(
                    PFPosition(
                      position: newPosition,
                      srcDirection: entranceDirection,
                      cost: newCost
                    )
                  )
                }
                
              }
              
            }

          }
          
          /// Save room distances
          assert(!currDistances.keys.contains(room.id))
          currDistances[room.id] = shortestDistances
        }
        
        /// Replace previous with current
        assert(currDistances.count == distances.count)
        distances = currDistances
      }
      
      /// Get the distance from left to right
      guard let mainDistances = distances["T"] else {
        preconditionFailure("Source room T is missing")
      }
      return mainDistances[.left, .right] - 1
    }
  }

}

private extension Array {
  
  func isValid<T>(_ position: Day12.Position) -> Bool where Element == [T] {
    return indices.contains(position.y) && self[position.y].indices.contains(position.x)
  }
  
  subscript<T>(_ position: Day12.Position) -> T where Element == [T] {
    get { self[position.y][position.x] }
    set { self[position.y][position.x] = newValue }
  }
  
}
