import Algorithms
import RegexBuilder

struct Day07: AdventDay {
  var data: String

  private static var absoluteRegex: some RegexComponent<(Substring, Substring, Substring, Substring)> {
    Regex {
      Anchor.startOfSubject
      Capture {
        OneOrMore(.word)
      }
      " is at "
      Capture {
        OneOrMore(.digit)
      }
      ","
      Capture {
        OneOrMore(.digit)
      }
      Anchor.endOfSubject
    }
  }

  private static var relativeRegex: some RegexComponent<(Substring, Substring, Substring, Substring, Substring)> {
    let coordinateRegex = Regex {
      Optionally {
        ChoiceOf {
          "+"
          "-"
        }
        OneOrMore(.digit)
      }
    }

    return Regex {
      Anchor.startOfSubject
      Capture {
        OneOrMore(.word)
      }
      " is "
      Capture {
        coordinateRegex
      }
      ","
      Capture {
        coordinateRegex
      }
      " from "
      Capture {
        OneOrMore(.word)
      }
      Anchor.endOfSubject
    }
  }

  private static var betweenRegex: some RegexComponent<(Substring, Substring, Substring, Substring)> {
    Regex {
      Anchor.startOfSubject
      Capture {
        OneOrMore(.word)
      }
      " is between "
      Capture {
        OneOrMore(.word)
      }
      " and "
      Capture {
        OneOrMore(.word)
      }
      Anchor.endOfSubject
    }
  }

  struct Coordinate: Hashable, Codable {
    var x: Int
    var y: Int

    static func + (lhs: Coordinate, rhs: Coordinate) -> Coordinate {
      return Coordinate(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    static prefix func - (rhs: Coordinate) -> Coordinate {
      return Coordinate(x: -rhs.x, y: -rhs.y)
    }

    static func between(_ a: Coordinate, _ b: Coordinate) -> Coordinate {
      return Coordinate(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    static var zero: Coordinate {
      return Coordinate(x: 0, y: 0)
    }

  }

  struct LocationDescriptor: Hashable {

    enum Location: Hashable {
      case absolute(Coordinate)
      case relative(Coordinate, to: String)
      case between(String, String)
    }

    let id: String
    let location: Location
    let dependencies: Set<String>

    init(id: String, location: Location, dependencies: Set<String> = .init()) {
      self.id = id
      self.location = location
      self.dependencies = dependencies
    }

    init?<S: StringProtocol>(from instruction: S) where S.SubSequence == Substring {

      /// Check if the instruction is an absolute location
      if let match = instruction.wholeMatch(of: absoluteRegex) {
        guard let x = Int(match.2), let y = Int(match.3) else { return nil }
        let location = Location.absolute(.init(x: x, y: y))
        self.init(id: String(match.1), location: location)
        return
      }

      /// Check if the instruction is a relative location
      if let match = instruction.wholeMatch(of: relativeRegex) {
        guard let x = Int(match.2), let y = Int(match.3) else { return nil }
        let id = String(match.1)
        let relativeCoordinate = Coordinate(x: x, y: y)
        let relativeTo = String(match.4)
        let location = Location.relative(relativeCoordinate, to: relativeTo)
        self.init(id: id, location: location, dependencies: [relativeTo])
        return
      }

      /// Check if the instruction is a between location
      if let match = instruction.wholeMatch(of: betweenRegex) {
        let id = String(match.1)
        let locationA = String(match.2)
        let locationB = String(match.3)
        let location = Location.between(locationA, locationB)
        self.init(id: id, location: location, dependencies: [locationA, locationB])
        return
      }

      /// Otherwise the instruction is invalid
      return nil
    }

  }

  var locations: [LocationDescriptor] {
    data
      .split(separator: "\n")
      .map { LocationDescriptor(from: $0)! }
  }

  func part1() async throws -> Coordinate {
    var locations = self.locations
    var knownLocations: [String : Coordinate] = [:]
    return findCoordinate(for: "SHOVEL", descriptors: &locations, knownLocations: &knownLocations)
  }

  func part2() async throws -> Coordinate {
    let locations = self.locations
    let executionContext = try await PythonExecutionContext.prepare()
    let result = try await executionContext.execute(.findLocation, input: locations, decodingOutputAs: [String : Coordinate].self)
    return result["X"]!
  }

  private func findCoordinate(
    for id: String,
    descriptors: inout [LocationDescriptor],
    knownLocations: inout [String : Coordinate]
  ) -> Coordinate {
    while knownLocations[id] == nil {
      for location in descriptors {

        /// Ignore already known locations
        guard !knownLocations.keys.contains(location.id) else { continue }

        /// Check if the current location has any unknown depdencies
        guard location.dependencies.subtracting(knownLocations.keys).isEmpty else { continue }

        /// Store the computed location
        switch location.location {
        case .absolute(let coordinate):
          knownLocations[location.id] = coordinate
        case .relative(let coordinate, to: let src):
          knownLocations[location.id] = coordinate + knownLocations[src]!
        case .between(let a, let b):
          knownLocations[location.id] = .between(knownLocations[a]!, knownLocations[b]!)
        }

        break
      }
    }
    return knownLocations[id]!
  }

}

extension Day07.LocationDescriptor: Encodable {

  enum CodingKeys: String, CodingKey {
    case id
    case type
    case coordinate
    case source
    case destination
  }

  func encode(to encoder: any Encoder) throws {
    var keyedContainer = encoder.container(keyedBy: CodingKeys.self)
    try keyedContainer.encode(id, forKey: .id)

    switch location {
    case .absolute(let coordinate):
      try keyedContainer.encode("absolute", forKey: .type)
      try keyedContainer.encode(coordinate, forKey: .coordinate)
    case .relative(let coordinate, to: let source):
      try keyedContainer.encode("relative", forKey: .type)
      try keyedContainer.encode(coordinate, forKey: .coordinate)
      try keyedContainer.encode(source, forKey: .source)
    case .between(let source, let destination):
      try keyedContainer.encode("between", forKey: .type)
      try keyedContainer.encode(source, forKey: .source)
      try keyedContainer.encode(destination, forKey: .destination)
    }
  }

}
