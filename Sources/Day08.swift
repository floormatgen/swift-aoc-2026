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

    init?(from string: String, extended: Bool = false) {
      guard let match = try? Input.regex.regex.wholeMatch(in: string) else { return nil }
      self.init(
        seed: String(match.1),
        start: extended ? match.2 + 100000000000000 : match.2,
        length: match.3
      )
    }

  }

  func part1() async throws -> String {
    let input = Input(from: data)!
//    return Day08.findPasswordByCopyString(input: input)
//    return Day08.findPasswordByIgnoringVoid(input: input)
    return Day08.findPasswordByGoBack(input)
  }

  func part2() async throws -> String {
    let input = Input(from: data, extended: true)!
//    return Day08.findPasswordByIgnoringVoid(input: input)
    return Day08.findPasswordByGoBack(input)
  }

  static func findPasswordByCopyString(input: Input) -> String {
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

  static func findPasswordByIgnoringVoid(input: Input) -> String {
    var pos = input.seed.count
    let chunkSequence = ChunkSequence(seed: input.seed)

    let passwordStart = input.start - 1
    let passwordEnd   = passwordStart + input.length
    var buffer = ""

    for chunk in chunkSequence {

      /// Stop if we have already captured the password
      guard pos <= passwordEnd else { break }

      /// Update the current position
      defer { pos += chunk.count }

      /// Check if the current chunk could contain part of the password
      guard pos + chunk.count >= passwordStart else { continue }

      /// Add the password to ``buffer``
      /// - Chunks are not reversed, so we do that here
      buffer += chunk.reversed()
    }

    /// Extract the password from the end
    let end   = buffer.index(buffer.endIndex, offsetBy: passwordEnd - pos)
    let start = buffer.index(end, offsetBy: -input.length)
    return String(buffer[start..<end])
  }

  struct ChunkSequence: Sequence {
    let seed: String

    init(seed: String) {
      self.seed = seed
    }

    struct Iterator: IteratorProtocol {
      var buffer: String
      var nextBuffer: Int
      var nextChunk: Int

      init(seed: String) {
        self.buffer = seed
        self.nextChunk = 1
        self.nextBuffer = 1
      }

      mutating func next() -> Substring? {

        // Check if we need to expand the buffer
        if buffer.count <= (2 * nextChunk) {
          let start = buffer.index(buffer.startIndex, offsetBy: nextBuffer - 1)
          let end   = buffer.index(start, offsetBy: nextBuffer)
          buffer += buffer[start..<end].reversed()
          nextBuffer += 1
        }

        let start = buffer.index(buffer.startIndex, offsetBy: nextChunk - 1)
        let end   = buffer.index(start, offsetBy: nextChunk)
        nextChunk += 1
        return buffer[start..<end]
      }

    }

    func makeIterator() -> Iterator {
      return Iterator(seed: seed)
    }

  }

  /// Most optimal solution
  static func findPasswordByGoBack(_ input: Input) -> String {
    var password = String()
    password.reserveCapacity(input.length)

    /// Finds the character at the provided index
    func findSource(_ index: Int) -> Character {

      /// First check if the index is already within the seed
      guard index >= input.seed.count else {
        return input.seed[input.seed.index(input.seed.startIndex, offsetBy: index)]
      }

      /// We first find the group number
      ///
      /// - Each group is a chunk of repeated characters, ignoring the seed
      /// - The seed can be considered to be in group 0
      /// - Each group is as long as its group number
      ///
      /// Each group has a size of:
      /// ```
      /// size = ((g * g) - g) / 2
      /// ```
      ///
      /// Use binary search to find the group number off the index
      let groupNumber: Int
      do {
        var begin = 1
        var end = Int(Int32.max)
        var bestGroupNumber = Int.min
        let index = index - input.seed.count

        while begin <= end {
          let mid = (begin + end) / 2
          let size = ((mid * mid) - mid) / 2

          if size <= index {
            bestGroupNumber = mid
            begin = mid + 1
          } else {
            end = mid - 1
          }
        }

        groupNumber = bestGroupNumber
      }

      /// Get the group responsible for the current section
      let backGroup = (index - input.seed.count) - (groupNumber * (groupNumber - 1)) / 2

      /// Keep moving upwards
      return findSource(2 * groupNumber - 2 - backGroup)
    }

    for i in (0..<input.length) {
      password.append(findSource(input.start + i - 1))
    }

    return password
  }

}
