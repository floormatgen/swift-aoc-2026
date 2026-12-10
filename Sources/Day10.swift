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
      let robotInitialPositions = findObjects(matching: .robot, in: map)
      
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
  
  private func findObjects(matching object: Object, in map: Map) -> [Position] {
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
    
    struct BFSPosition {
      var position: Position
      var cost: Int
    }
    
    func isValidPosition(_ position: Position) -> Bool {
      return map.indices.contains(position.y) && map[position.y].indices.contains(position.x)
    }
    
    func isValid(_ position: Position) -> Bool {
      guard isValidPosition(position) else { return false }
      let object = map[position.y][position.x]
      return object == .path || object == .shelter
    }
    
    func objectAt(_ position: Position) -> Object? {
      guard isValidPosition(position) else { return nil }
      return map[position.y][position.x]
    }
    
    assert(objectAt(source) == .robot, "Must start from a robot")
    
    var positions = OrderedDictionary<Position, Int>()
    var visited = Set<Position>()
    var queue = Deque<BFSPosition>()
    visited.insert(source)
    queue.append(BFSPosition(position: source, cost: 0))
    
    while let curr = queue.popFirst() {
      let pos   = curr.position
      let cost  = curr.cost
      
      /// Check if we have found a shelter
      if objectAt(pos) == .shelter {
        positions[pos] = cost
      }
      
      /// Check available moves
      let moves: InlineArray<_, Position> = [pos.above, pos.below, pos.left, pos.right]
      for newPos in moves {
        if isValid(newPos), !visited.contains(newPos) {
          let newCost = cost + 1
          visited.insert(newPos)
          queue.append(BFSPosition(position: newPos, cost: newCost))
        }
      }
    }
    
    return positions
  }
  
}
