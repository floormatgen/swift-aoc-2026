import Algorithms
import Collections

struct Day06: AdventDay {
  var data: String
  
  var connections: [ConnectionDescriptor] {
    data
      .split(separator: "\n")
      .map{ ConnectionDescriptor(from: $0)! }
  }
  
  struct ConnectionDescriptor: Hashable, Comparable {
    var node: Int
    var connections: Set<Int>
    
    init(node: Int, connections: Set<Int>) {
      self.node = node
      self.connections = connections
    }
    
    init?<S: StringProtocol>(from string: S) where S.SubSequence == Substring {
      
      /// Find the hyphen, which separates the node from its connections
      guard let hyphenIndex = string.firstIndex(of: "-"),
            let node = Int(string[..<hyphenIndex]) else { return nil }
      
      /// Add connections
      let connectionsComponent = string[string.index(after: hyphenIndex)...]
      var connections = Set<Int>()
      for connection in connectionsComponent.split(separator: ",") {
        guard let connection = Int(connection) else { return nil }
        connections.insert(connection)
      }
      
      self.init(node: node, connections: connections)
    }
    
    static func toNodeDictionary(_ connections: some Collection<ConnectionDescriptor>) -> [Int : ConnectionDescriptor] {
      Dictionary(uniqueKeysWithValues: connections.map { ($0.node, $0) })
    }
    
    static func normalise(connections: some Collection<ConnectionDescriptor>) -> [Int : ConnectionDescriptor] {
      var connectionDescriptors = ConnectionDescriptor.toNodeDictionary(connections)
      
      /// Update all connections
      for (n, connections) in connectionDescriptors {
        for connection in connections.connections {
          connectionDescriptors[connection, default: .init(node: connection, connections: [])].connections.insert(n)
        }
      }
      
      return connectionDescriptors
    }
    
    /// We prefer to use nodes with less outgoing connections first
    /// - Nodes with `2` connections are corners
    /// - Nodes with `3` connections are edges
    /// - Nodes with `4` connections are inside the grid
    /// Nodes that have `0-1` or `5+` connections are invalid
    static func < (lhs: Self, rhs: Self) -> Bool {
      if lhs.connections.count != rhs.connections.count {
        return lhs.connections.count < rhs.connections.count
      }
      return lhs.node < rhs.node
    }
    
  }
  
  struct Coordinate {
    var y: Int
    var x: Int
  }
  
  struct Grid {
    var nodes: [[Int]]
    
    init(nodes: [[Int]]) {
      self.nodes = nodes
    }
    
    /// When scanning edges, indicates what we are currently scanning
    private enum State: Equatable {
      case row
      case column
      
      mutating func toggle() {
        switch self {
        case .row: self = .column
        case .column: self = .row
        }
      }
    }

    init(from connections: some Collection<ConnectionDescriptor>) {
      let connections = ConnectionDescriptor.normalise(connections: connections)
      
      /// First get the ring of nodes around the outside
      var edgeRing = [Int]()
      /// Make sure we don't add a node multiple times
      var seenSet = Set<Int>()
      
      /// Used to measure the length of the grid, and to sanity check connections
      var rowCount = Int.min
      var colCount = Int.min
      var state = State.row
      var currentCount = 2
      
      /// Find any connection that has a `connections.count` of 2
      guard let startNode = connections.values.first(where: { $0.connections.count == 2 }) else {
        preconditionFailure("Could not find any corner nodes")
      }
      edgeRing.append(startNode.node)
      seenSet.insert(startNode.node)
      
      /// Add the rest of the edge nodes
      outer: while true {
        let previousNode = edgeRing.last!
        let previousConnection = connections[previousNode]!
        
        /// Update the current node count on each iteration
        defer { currentCount += 1 }
        
        /// In this stage, we are only interested in nodes with `2` or `3` connections
        for c in previousConnection.connections {
          let connections = connections[c]!.connections
          
          /// Check if we have reached the beginning
          if c == edgeRing.first!, state == .column, colCount != .min {
            assert(connections.count == 2)
            break outer
          }
          
          /// Make sure we choose an unseen edge node
          guard !seenSet.contains(c), (2...3).contains(connections.count) else { continue }
          
          /// If we are at a corner, record counts and update ``state``
          if connections.count == 2 {
            switch state {
            case .row:
              if rowCount == .min {
                rowCount = currentCount
              }
              assert(rowCount == currentCount, "Paralell edges must be the same length")
            case .column:
              if colCount == .min {
                colCount = currentCount
              }
              assert(colCount == currentCount, "Paralell edges must be the same length")
            }
            currentCount = 1
            state.toggle()
          }
          
          /// Otherwise, add the node to the ring and mark it as seen
          edgeRing.append(c)
          seenSet.insert(c)
          
          /// Continue to the next edge node
          continue outer
        }
        
        preconditionFailure("Failed to find a valid connection at node: \(previousNode)")
      }
      
      // Check invariants so far
      assert(rowCount > 0, "Failed to record row count")
      assert(colCount > 0, "Failed to record column count")
      assert(state == .column, "Failed to complete ring")
      assert(edgeRing.count == (2 * rowCount + 2 * colCount - 4), "Ring count does not match expected value")
      
      /// We now know the size, so allocate storage for the grid
      var nodes = [[Int]](
        repeating: .init(
          repeating: .min, count: colCount
        ),
        count: rowCount
      )
      
      /// Fill the edges
      do {
        var y = 0
        var x = 0
        var isReversed = false
        var state = State.row
        
        for edge in edgeRing {
          nodes[y][x] = edge
          
          /// Check if we have reached the edges of the grid
          switch state {
          case .row:
            if x == colCount - 1 || (isReversed && x == 0) {
              state = .column
            }
          case .column:
            if y == rowCount - 1 || (isReversed && y == 0) {
              state = .row
              isReversed.toggle()
            }
          }
          
          /// Update location
          switch state {
          case .row:
            x += isReversed ? -1 : 1
          case .column:
            y += isReversed ? -1 : 1
          }
        }
        
        /// Make sure we reached the initial position again
        assert(
          y == 0 &&
          x == 0 &&
          isReversed &&
          state == .column,
          "Did not return to start")
      }
      
      /// Fill the rest of the grid
      do {
        for y in nodes.indices.dropFirst().dropLast() {
          for x in nodes[y].indices.dropFirst().dropLast() {
            
            /// Get the valid connections for the top and left nodes
            let topConnections = connections[nodes[y - 1][x]]!.connections
            let leftConnections = connections[nodes[y][x - 1]]!.connections
            let validNodes = topConnections.intersection(leftConnections).subtracting(seenSet)
            /// If the grid is valid, there should only be 1 valid node
            precondition(validNodes.count == 1, "Should only be 1 valid node")
            let node = validNodes.first!
            
            nodes[y][x] = node
            seenSet.insert(node)
          }
        }
      }

      /// Call memberwise init
      self.init(nodes: nodes)
    }
    
    /// Returns the middle node
    var middle: Int {
      let rows = nodes.count
      precondition(rows % 2 == 1, "Row count must be odd")
      let cols = nodes[0].count
      precondition(cols % 2 == 1, "Col count must be odd")
      return nodes[rows / 2][cols / 2]
    }
    
    var rowCount: Int {
      nodes.count
    }
    
    var colCount: Int {
      guard let firstRow = nodes.first else { return 0 }
      return firstRow.count
    }
    
    @available(*, unavailable, message: "Use adaptor instead")
    mutating func rotate() {
      precondition(nodes.count > 0, "Cannot rotate empty grid")
      
      var newNodes = [[Int]](
        repeating: .init(
          repeating: .min,
          count: nodes.count
        ),
        count: nodes[0].count
      )
      
      for (y, row) in nodes.enumerated() {
        for (x, node) in row.enumerated() {
          newNodes[x][nodes.count - 1 - y] = node
        }
      }
      
      nodes = newNodes
    }
    
    func coordinates(for node: Int) -> Coordinate? {
      for (y, row) in nodes.enumerated() {
        for (x, n) in row.enumerated() where n == node {
          return Coordinate(y: y, x: x)
        }
      }
      return nil
    }
      
  }
  
  struct GridAdaptor {
    private let base: Grid
    private var orientation: Orientation = .up
    private var isFlipped: Bool = false
    
    enum Orientation {
      case up
      case right
      case down
      case left
      
      mutating func rotate() {
        switch self {
        case .up:
          self = .right
        case .right:
          self = .down
        case .down:
          self = .left
        case .left:
          self = .up
        }
      }
    }
    
    init(_ base: Grid) {
      self.base = base
    }
    
    subscript(position: Coordinate) -> Int {
      get { self[position.y, position.x] }
    }
    
    subscript(y: Int, x: Int) -> Int {
      get {
        var y: Int = y
        
        /// Account for a flipped board
        if isFlipped {
          y = rowCount - 1 - y
        }
        
        switch orientation {
        case .up:
          return base.nodes[y][x]
        case .right:
          return base.nodes[x][y]
        case .down:
          return base.nodes[base.rowCount - y - 1][base.colCount - x - 1]
        case .left:
          return base.nodes[base.colCount - x - 1][base.rowCount - y - 1]
        }
        
      }
    }
    
    mutating func rotate() {
      orientation.rotate()
    }
    
    mutating func flip() {
      isFlipped.toggle()
    }
    
    var colCount: Int {
      switch orientation {
      case .up, .down:
        return base.colCount
      case .right, .left:
        return base.rowCount
      }
    }
    
    var rowCount: Int {
      switch orientation {
      case .up, .down:
        return base.rowCount
      case .right, .left:
        return base.colCount
      }
    }
    
    func coordinates(for node: Int) -> Coordinate? {
      for y in 0..<base.rowCount {
        for x in 0..<base.colCount {
          guard self[y, x] == node else { continue }
          return Coordinate(y: y, x: x)
        }
      }
      return nil
    }
    
  }
  
  func part1() async throws -> Any {
    let grid = Grid(from: connections)
    return grid.middle
  }
  
  func part2() async throws -> Any {
    var grid = GridAdaptor(Grid(from: connections))
    
    /// Get the coordinates relative to each other
    let position1 = Coordinate(y: 30, x: 47)
    let offset2 = Coordinate(y: 59 - 30, x: 29 - 47)
    let offset3 = Coordinate(y: 35 - 30, x: 56 - 47)
    
    for _ in 0..<2 {
      defer { grid.flip() }
      
      rotationLoop: for _ in 0..<3 {
        defer { grid.rotate() }
        
        for y in 0..<grid.rowCount {
          for x in 0..<grid.colCount {
            
            /// Find the node with id `1`
            guard grid[y, x] == 1 else { continue }
            
            /// See if the offsets are in bounds
            guard (0..<grid.rowCount).contains(offset2.y + y),
                  (0..<grid.colCount).contains(offset2.x + x),
                  (0..<grid.rowCount).contains(offset2.y + y),
                  (0..<grid.colCount).contains(offset2.x + x) else { continue rotationLoop }
            
            /// See if the values match
            guard grid[offset2.y + y, offset2.x + x] == 2,
                  grid[offset3.y + y, offset3.x + x] == 3 else { continue rotationLoop }
            
            /// If the values match, try to find `2026`
            var gridCoordinates = grid.coordinates(for: 2026)!
            
            /// Convert grid coordinates
            gridCoordinates.y -= y
            gridCoordinates.y += position1.y
            gridCoordinates.x -= x
            gridCoordinates.x += position1.x
            
            return gridCoordinates
          }
        }
      }
    }
    
    preconditionFailure("No solution")
  }
  
  
}
