import Testing

@testable import AdventOfCode

struct Day07Tests {
  
  static let instructionTests: [(String, Day07.LocationDescriptor)] = [
    ("A is at 10606,13707",       .init(id: "A", location: .absolute(.init(x: 10606, y: 13707)))),
    ("B is +17,-161 from A",      .init(id: "B", location: .relative(.init(x: 17, y: -161), to: "A"), dependencies: ["A"])),
    ("C is -91,+60 from D",       .init(id: "C", location: .relative(.init(x: -91, y: 60), to: "D"), dependencies: ["D"])),
    ("E is at 10379,13888",       .init(id: "E", location: .absolute(.init(x: 10379, y: 13888)))),
    ("G is +0,-0 from H",         .init(id: "G", location: .relative(.init(x: 0, y: 0), to: "H"), dependencies: ["H"])),
    ("SHOVEL is between F and C", .init(id: "SHOVEL", location: .between("F", "C"), dependencies: ["F", "C"])),
    ("F is at 9960,13817",        .init(id: "F", location: .absolute(.init(x: 9960, y: 13817)))),
    ("D is between E and B",      .init(id: "D", location: .between("E", "B"), dependencies: ["E", "B"])),
  ]
  
  static let part1Tests: [(String, Day07.Coordinate)] = [
    ("""
      A is at 10606,13707
      B is +17,-161 from A
      C is -91,+60 from D
      E is at 10379,13888
      G is +0,-0 from H
      SHOVEL is between F and C
      F is at 9960,13817
      D is between E and B
      """, .init(x: 10185, y: 13797)),
  ]
  
  @Test(arguments: instructionTests)
  func testInstructions(_ data: String, _ answer: Day07.LocationDescriptor) async throws {
    let result = try #require(Day07.LocationDescriptor(from: data))
    #expect(result == answer)
  }
  
  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ answer: Day07.Coordinate) async throws {
    let challenge = Day07(data: data)
    let result = try await challenge.part1()
    #expect(result == answer)
  }
  
}
