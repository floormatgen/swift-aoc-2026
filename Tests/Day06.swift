import Testing

@testable import AdventOfCode

struct Day06Tests {
  
  static let connectionDescriptorTests: [(String, Day06.ConnectionDescriptor)] = [
    ("7-8", .init(node: 7, connections: [8])),
    ("6-9,8", .init(node: 6, connections: [9, 8])),
    ("1-4,6", .init(node: 1, connections: [4, 6])),
    ("5-7,6,2", .init(node: 5, connections: [7, 6, 2])),
    ("9-2,4", .init(node: 9, connections: [2, 4])),
    ("3-1", .init(node: 3, connections: [1])),
    ("8-3", .init(node: 8, connections: [3]))
  ]
  
  static let part1Tests: [(String, Int)] = [
    ("""
      7-8
      6-9,8
      1-4,6
      5-7,6,2
      9-2,4
      3-1
      8-3
      """, 6),
  ]
  
  @Test(arguments: connectionDescriptorTests)
  func testConnectionDescriptor(_ input: String, _ expected: Day06.ConnectionDescriptor) async throws {
    let descriptor = try #require(Day06.ConnectionDescriptor(from: input))
    #expect(descriptor == expected)
  }
  
  @Test
  func testGridCanPlaceEdges() async throws {
    let testConnections = [
      "7-8",
      "6-9,8",
      "1-4,6",
      "5-7,6,2",
      "9-2,4",
      "3-1",
      "8-3",
    ]
    
    let grid = Day06.Grid(from: testConnections.map { Day06.ConnectionDescriptor(from: $0)! })
    #expect(grid.nodes.count == 3)
    #expect(grid.nodes[0].count == 3)
  }
  
  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ answer: Int) async throws {
    let challenge = Day06(data: data)
    let result = try #require(try await challenge.part1() as? Int)
    #expect(result == answer)
  }
  
}
