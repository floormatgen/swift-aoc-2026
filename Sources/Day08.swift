import Algorithms
import RegexBuilder

struct Day08: AdventDay {
  var data: String
  
  struct Input: Hashable {
    let seed: String
    let start: Int
    let length: Int
    
    private static var regex: some RegexComponent<(Substring, Substring, Int, Int)> {
      Regex {
        Anchor.startOfSubject
        "Seed: "
        Capture {
          OneOrMore(.word)
        }
        "\n"
        "Password start: "
        TryCapture {
          OneOrMore(.digit)
        } transform: { match in
          Int(match)
        }
        "\n"
        "Password length: "
        TryCapture {
          OneOrMore(.digit)
        } transform: { match in
          Int(match)
        }
        Optionally {
          "\n"
        }
        Anchor.endOfSubject
      }
    }
    
    init(seed: String, start: Int, length: Int) {
      self.seed = seed
      self.start = start
      self.length = length
    }
    
    init?(from string: String) {
      guard let match = try? Input.regex.regex.wholeMatch(in: string) else { return nil }
      self.init(seed: String(match.1), start: match.2, length: match.3)
    }
    
  }
  
  var input: Input {
    Input(from: data)!
  }
  
  func part1() async throws -> String {
    let input = self.input
    return findPasswordByCopyString(input: input)
  }
  
  private func findPasswordByCopyString(input: Input) -> String {
    var curr = input.seed
    
    // Expand the seed until the password is found
    var n = 1
    while curr.count < (input.start + input.length) {
      defer { n += 1 }
      
      // Find the start and end of the segment
      let segmentStart = curr.index(curr.startIndex, offsetBy: n - 1)
      let segmentEnd   = curr.index(segmentStart, offsetBy: n)
      
      let segment = curr[segmentStart..<segmentEnd]
      curr += segment.reversed()
    }
    
    let passwordStart = curr.index(curr.startIndex, offsetBy: input.start - 1)
    let passwordEnd   = curr.index(passwordStart, offsetBy: input.length)
    
    return String(curr[passwordStart..<passwordEnd])
  }
}
