import Algorithms
import Collections

struct Day10: AdventDay {
  var data: String
  
  enum Object: Character {
    case path     = "."
    case crystal  = "#"
    case robot    = "@"
    case shelter  = "S"
  }
  
  struct Position: Hashable {
    var y: Int
    var x: Int
    
    enum Move: CaseIterable {
      case above
      case below
      case left
      case right
    }
    
    var above: Position {
      return Position(y: y - 1, x: x)
    }
    
    var below: Position {
      return Position(y: y + 1, x: x)
    }
    
    var left: Position {
      return Position(y: y, x: x - 1)
    }
    
    var right: Position {
      return Position(y: y, x: x + 1)
    }
    
    var moves: some Iterable<Position, Never> {
      let moves: InlineArray = [above, below, left, right]
      return moves
    }
    
    func position(after move: Move, in map: Map) -> Position {
      let proposedPosition: Position
      
      switch move {
      case .above:
        proposedPosition = above
      case .below:
        proposedPosition = below
      case .left:
        proposedPosition = left
      case .right:
        proposedPosition = right
      }
      
      // Check if the position is valid
      guard isValid(proposedPosition, in: map) else { return self }
      return proposedPosition
    }
    
  }
  
  private struct BFSPosition: Hashable {
    var position: Position
    var cost: Int
  }
  
  typealias Map = [[Object]]
  
  var maps: [Map] {
    data.split(separator: "\n\n").map {
      $0.split(separator: "\n").map {
        $0.map { Object(rawValue: $0)! }
      }
    }
  }
  
  func part1() async throws -> Int {
    let maps = self.maps
    var product = 1
    
    /// Handle each map separately
    for map in maps {
      var sum = 0
      
      /// First find the positions of each robot
      let robotInitialPositions = Self.findObjects(matching: .robot, in: map)
      
      /// BFS the maze to find the shortest path for each robot
      for robotPosition in robotInitialPositions {
        
        /// Find the min distance to each shelter
        let distances = distances(to: .shelter, fromSource: robotPosition, in: map)
        let minDistance = distances.values.first!
        sum += minDistance
      }
      
      product *= sum
    }
    
    return product
  }
  
  func part2() async throws -> Int {
    let maps = self.maps
    var product = 1
    
    for map in maps {
      var cost = Int.max
      
      struct CompositePosition: Comparable {
        var positions: Set<Position>
        var heuristic: Int
        
        static func < (lhs: CompositePosition, rhs: CompositePosition) -> Bool {
          lhs.heuristic < rhs.heuristic
        }
        
      }
      
      /// Get distance from each shelter
      /// - This will be used as the A\* heuristic.
      let shelterDistances  = Self.minDistances(from: .shelter, in: map)
      let shelterPositions  = Set(Self.findObjects(matching: .shelter, in: map))
      let robotLocations    = Set(Self.findObjects(matching: .robot, in: map))
      precondition(shelterPositions.count == robotLocations.count)
      
      /// A\* state
      var costs       = [Set<Position>: Int]()
      var closedSet   = Set<Set<Position>>()
      var openSet     = Set<Set<Position>>()
      var openHeap    = Heap<CompositePosition>()
      
      func savedCost(_ n: Set<Position>) -> Int {
        return costs[n, default: .max]
      }
      
      do {
        let startPositions = CompositePosition(positions: robotLocations, heuristic: .max)
        costs[startPositions.positions] = 0
        openSet.insert(startPositions.positions)
        openHeap.insert(startPositions)
      }
      
      while let curr = openHeap.popMin() {
        guard openSet.contains(curr.positions) else { continue }
        openSet.remove(curr.positions)
        closedSet.insert(curr.positions)
        
        let currCost = costs[curr.positions]!
        
        /// Check if we are at the goal
        guard curr.positions != shelterPositions else {
          cost = currCost
          break
        }
        
        for move in Position.Move.allCases {
          let newPositions = curr.positions.positions(after: move, in: map)
          
          /// Ignore moves that don't go anywhere
          guard newPositions != curr.positions else { continue }
          
          /// Calculate score
          let moveCost = currCost + 1
          
          if openSet.contains(newPositions), moveCost < savedCost(newPositions) {
            openSet.remove(newPositions)
          }
          if closedSet.contains(newPositions), moveCost < savedCost(newPositions) {
            closedSet.remove(newPositions)
          }
          if !openSet.contains(newPositions), !closedSet.contains(newPositions) {
            costs[newPositions] = moveCost
            openSet.insert(newPositions)
            
            /// Get the heuristic
            let heuristic = newPositions.reduce(0) { partialResult, position in
              max(partialResult, shelterDistances[position.y][position.x])
            }
            
            openHeap.insert(CompositePosition(positions: newPositions, heuristic: moveCost + heuristic))
          }
        }
      }
      
      guard cost != .max else {
        preconditionFailure("No solution")
      }
      
      product *= cost
    }
    
    return product
  }
  
  private static func isValidPosition(_ position: Position, in map: Map) -> Bool {
    return map.indices.contains(position.y) && map[position.y].indices.contains(position.x)
  }
  
  private static func isValid(_ position: Position, in map: Map) -> Bool {
    guard isValidPosition(position, in: map) else { return false }
    let object = map[position.y][position.x]
    return object != .crystal
  }
  
  private static func objectAt(_ position: Position, in map: Map) -> Object? {
    guard isValidPosition(position, in: map) else { return nil }
    return map[position.y][position.x]
  }
  
  private static func findObjects(matching object: Object, in map: Map) -> [Position] {
    var result: [Position] = []
    for (i, row) in map.enumerated() {
      for (j, o) in row.enumerated() where object == o {
        result.append(Position(y: i, x: j))
      }
    }
    return result
  }
  
  private func distances(
    to object: Object,
    fromSource source: Position,
    in map: Map
  ) -> OrderedDictionary<Position, Int> {
    
    assert(Self.objectAt(source, in: map) == .robot, "Must start from a robot")
    
    var positions = OrderedDictionary<Position, Int>()
    var visited = Set<Position>()
    var queue = Deque<BFSPosition>()
    visited.insert(source)
    queue.append(BFSPosition(position: source, cost: 0))
    
    while let curr = queue.popFirst() {
      let pos   = curr.position
      let cost  = curr.cost
      
      /// Check if we have found a shelter
      if Self.objectAt(pos, in: map) == object {
        positions[pos] = cost
      }
      
      /// Check available moves
      for newPos in pos.moves {
        if Self.isValid(newPos, in: map), !visited.contains(newPos) {
          let newCost = cost + 1
          visited.insert(newPos)
          queue.append(BFSPosition(position: newPos, cost: newCost))
        }
      }
    }
    
    return positions
  }
  
  private static func minDistances(
    from object: Object,
    in map: Map
  ) -> [[Int]] {
    precondition(map.count > 0 && map[0].count > 0, "Map must not be empty")
    
    /// We first assume that all nodes are unreachable
    var distances = [[Int]](
      repeating: .init(
        repeating: .max,
        count: map[0].count
      ),
      count: map.count
    )
    
    /// First find the nodes for the objects we are interested in
    let objectLocations = Self.findObjects(matching: .shelter, in: map)
    
    /// Handle each object separately
    for objLoc in objectLocations {
      
      /// No moves are required if we are already on a shelter
      precondition(
        distances[objLoc.y][objLoc.x] == .max,
        "A shelter must not be reachable from other shelters."
      )
      
      /// BFS State
      var visited = Set<Position>()
      var queue = Deque<BFSPosition>()
      visited.insert(objLoc)
      queue.append(BFSPosition(position: objLoc, cost: 0))
      
      while let curr = queue.popFirst() {
        let pos   = curr.position
        let cost  = curr.cost
        
        /// Update ``distances``
        distances[pos.y][pos.x] = cost
        
        /// Check available moves
        for newPos in pos.moves where !visited.contains(newPos) {
          if let o = Self.objectAt(newPos, in: map), o != .crystal {
            let newCost = cost + 1
            visited.insert(newPos)
            queue.append(BFSPosition(position: newPos, cost: newCost))
          }
        }
      }
    }
    
    return distances
  }
  
}

extension Set<Day10.Position> {
  
  func positions(after move: Day10.Position.Move, in map: Day10.Map) -> Self {
    var newPositions = Set<Day10.Position>()
    newPositions.reserveCapacity(count)
    for position in self {
      newPositions.insert(position.position(after: move, in: map))
    }
    return newPositions
  }
  
}
