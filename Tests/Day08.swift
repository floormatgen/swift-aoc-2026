import Testing

@testable import AdventOfCode

struct Day08Tests {

  static let inputTests: [(String, Day08.Input)] = [
    ("""
      Seed: abcde
      Password start: 60
      Password length: 8
      """, .init(seed: "abcde", start: 60, length: 8))
  ]

  static let part1Tests: [(String, String)] = [
    ("""
      Seed: abcde
      Password start: 60
      Password length: 8
      """, "dceacbed"),
  ]

  static let chunkSequenceTests: [(String, [String])] = [
    ("abcde", [
      "a",
      "bc",
      "cde",
      "deac",
      "eacbe",
      "acbedc",
      "cbedcca",
      "bedccaed",
      "edccaedeb",
      "dccaedebca",
      "ccaedebcaec",
    ]),
  ]

  static let part2Tests: [(String, String)] = [
    ("""
      Seed: abcde
      Password start: 60
      Password length: 8
      """, "edebcaac"),
  ]

  @Test(arguments: inputTests)
  func testInput(_ data: String, _ expected: Day08.Input) async throws {
    let result = Day08.Input(from: data)
    #expect(result == expected)
  }

  @Test(arguments: chunkSequenceTests)
  func testChunkSequence(_ data: String, _ expected: [String]) async throws {
    let chunkSequence = Day08.ChunkSequence(seed: data)
    for (chunk, expectedChunk) in zip(chunkSequence, expected) {
      #expect(String(chunk) == expectedChunk)
    }
  }

  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ expected: String) async throws {
    let challenge = Day08(data: data)
    let result = try await challenge.part1()
    #expect(result == expected)
  }

 @Test(arguments: part2Tests)
 func testPart2(_ data: String, _ expected: String) async throws {
   let challenge = Day08(data: data)
   let result = try await challenge.part2()
   #expect(result == expected)
 }

}
