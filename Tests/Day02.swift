import Testing

@testable import AdventOfCode

// Make a copy of this file for every day to ensure the provided smoke tests
// pass.
struct Day02Tests {
  // Smoke test data provided in the challenge question
  static let testDataPart1: [(String, Int)] = [

    // Provided
    ("obbvb", 16),
    ("roygbv", 11),
    ("vbgyor", 30),
    ("vvvvvv", 35),

    // Custom
    ("rrrrr", 30),

  ]

  static let testDataPart2: [(String, Int)] = [

    // Provided
    ("rybryb", 32),
    ("groovyyoyo", 55),
    ("roygbvroygbvroygbv", 103),

  ]

  @Test(arguments: testDataPart1)
  func testPart1(_ data: String, _ result: Int) async throws {
    let challenge = Day02(data: data)
    #expect(challenge.part1() == result)
  }

  @Test(arguments: testDataPart2)
  func testPart2(_ data: String, _ result: Int) async throws {
    let challenge = Day02(data: data)
    #expect(challenge.part2() == result)
  }
}
