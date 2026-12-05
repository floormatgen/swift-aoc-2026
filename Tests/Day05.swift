import Testing

@testable import AdventOfCode

struct Day05Tests {
  
  static let buttonTests: [(String, Day05.Button)] = [
    ("[1]", .append("1")),
    ("[*2]", .multiply(2)),
    ("[/3]", .divide(3)),
    ("[4->5]", .mapping(from: "4", to: "5")),
    ("[oct]", .octal),
    ("[bksp]", .backspace),
  ]
  
  static let part1Tests: [(String, Int)] = [
    ("[9] [*9] [/2] [1->9] [oct] [bksp]\n", 4268),
  ]
  
  static let part2Tests: [(String, Int)] = [
    ("[9] [*9] [/2] [1->9] [oct] [bksp]\n", 35332647),
  ]
  
  @Test(arguments: buttonTests)
  func testButton(_ data: String, _ answer: Day05.Button) {
    let result = Day05.Button(from: data)
    #expect(result == answer)
  }
  
  @Test(arguments: part1Tests)
  func testPart1(_ data: String, _ answer: Int) async throws {
    let challenge = Day05(data: data)
    let result = try await challenge.part1()
    #expect(result == answer)
  }
  
  @Test(arguments: part2Tests)
  func testPart2(_ data: String, _ answer: Int) async throws {
    let challenge = Day05(data: data)
    let result = try await challenge.part2()
    #expect(result == answer)
  }
  
}
