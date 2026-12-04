import Testing

@testable import AdventOfCode

struct Day04Tests {
  
  static let part1Tests: [(String, Int)] = [
    ("rgbrgbrgbr", 3),
    ("?rv", 2),
    ("o??v???y", 5),
    ("??bg?v??", 4),
    ("??b?????", 1),
    ("???", 1),
  ]
  
  static let part2Tests: [(String, Int)] = [
    ("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r", 16),
  ]
  
  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ answer: Int) async throws {
    let challenge = Day04(data: "\(data)\n")
    let result = try await challenge.part1()
    #expect(result == answer)
  }
  
  @Test(arguments: part2Tests)
  func testPart2(_ data: String, _ answer: Int) async throws {
    let challenge = Day04(data: "\(data)\n")
    let result = try await challenge.part2()
    #expect(result == answer)
  }
  
}
