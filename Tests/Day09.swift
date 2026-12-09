import Testing

@testable import AdventOfCode

struct Day09Tests {
  
  static let part1Tests: [(String, Int)] = [
    ("""
      F-7
      |#|
      L-J
      """, 50104),
    ("""
      ..........
      .|.F..|...
      ..|....-..
      ...L.F-..J
      L...#...-.
      .....-...|
      ..7#L..|..
      |.........
      ..||..-.-.
      ..........
      """, 1853455),
  ]
  
  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ answer: Int) async throws {
    let challenge = Day09(data: data)
    let result = try await challenge.part1()
    #expect(result == answer)
  }
  
}
