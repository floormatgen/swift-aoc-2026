import Testing

@testable import AdventOfCode

struct Day12Tests {

  static let part1Tests: [(String, Int)] = [
    ("""
      Room "T":

      92tt9
      2929t
      TTt2T
      ttt29
      99t9t

      ##.##
      ##..#
      ..#..
      #...#
      ##.##


      Room "t":

      t9tt9
      9t2tt
      t9t9t
      tt22t
      9tt29

      ##.##
      ##..#
      ..#..
      #..##
      ##.##


      Room "9":

      92229
      ttt9t
      t2ttt
      t9t29
      9tt9t

      ##.##
      ###.#
      ..#..
      #.###
      ##.##


      Room "2":

      92299
      222t2
      222t2
      9t222
      29229

      ##.##
      #..##
      ..#..
      ##..#
      ##.##
      """, 19472200),
  ]
  
  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ expected: Int) async throws {
    let challenge = Day12(data: data)
    let answer = try await challenge.part1()
    #expect(answer == expected)
  }
}
