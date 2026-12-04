import Algorithms

struct Day02: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  enum Waypoint: Equatable, Hashable, CaseIterable {
    case red
    case orange
    case yellow
    case green
    case blue
    case violet

    init?(_ character: Character) {
      switch character {
      case "r":
        self = .red
      case "o":
        self = .orange
      case "y":
        self = .yellow
      case "g":
        self = .green
      case "b":
        self = .blue
      case "v":
        self = .violet
      default:
        return nil
      }
    }

    mutating func next() {
      switch self {
      case .red:
        self = .orange
      case .orange:
        self = .yellow
      case .yellow:
        self = .green
      case .green:
        self = .blue
      case .blue:
        self = .violet
      case .violet:
        self = .red
      }
    }

    mutating func previous() {
      switch self {
      case .red:
        self = .violet
      case .orange:
        self = .red
      case .yellow:
        self = .orange
      case .green:
        self = .yellow
      case .blue:
        self = .green
      case .violet:
        self = .blue
      }
    }
  }

  var instructions: [Waypoint] {
    data.compactMap(Waypoint.init)
  }

  func part1() -> Int {
    var distance = 0
    var current = Waypoint.red

    for instruction in instructions {
      repeat {
        current.next()
        distance += 1
      } while current != instruction
    }

    return distance
  }

  func part2() -> Int {
    var distance = 0
    var current = Waypoint.red
    var instructions = [Waypoint: Int]()

    for instruction in self.instructions {
      instructions[instruction, default: 0] += 1
    }

    while !instructions.isEmpty {
      // Attempt to get the best valid instruction
      var instruction: Waypoint? = nil
      var test = current

      while true {

        // See if we still have the preferred instruction
        if let c = instructions[test] {
          assert(c > 0)
          instruction = test

          if c == 1 {
            instructions.removeValue(forKey: test)
          } else {
            instructions[test] = c - 1
          }

          break
        }

        // Otherwise move back
        test.previous()
      }

      // Check if a valid instruction was found
      guard let instruction else { break }

      // Apply the instruction
      repeat {
        current.next()
        distance += 1
      } while current != instruction
    }

    return distance
  }

}
