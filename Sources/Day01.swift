import Algorithms

struct Day01: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var entities: [Int] {
    data.split(separator: "\n").compactMap { Int($0) }
  }

  func part1() -> Int {
    var idCounts: [Int: Int] = [:]

    for id in entities {
      idCounts[id, default: 0] += 1
    }

    let mostCommonIds = best3Ids(in: idCounts, largest: true)

    // Multiply the ids together
    return combine(mostCommonIds)
  }

  func part2() -> Int {
    var idCounts: [Int: Int] = [:]

    for id in entities {
      idCounts[id, default: 0] += 1
    }

    let leastCommonIds = best3Ids(in: idCounts, largest: false)

    return combine(leastCommonIds)
  }

  private func best3Ids(in counts: [Int: Int], largest: Bool) -> InlineArray<3, (id: Int, count: Int)> {
    var bestIds : InlineArray<3, (id: Int, count: Int)>
    let comp: (Int, Int) -> Bool

    if largest {
      bestIds = .init(repeating: (id: 0, count: .min))
      comp = { $0 > $1 }
    } else {
      bestIds = .init(repeating: (id: 0, count: .max))
      comp = { $0 < $1 }
    }

    for (id, count) in counts {
      if !comp(bestIds[2].count, count) {
        bestIds[0] = bestIds[1]
        bestIds[1] = bestIds[2]
        bestIds[2] = (id, count)
      } else if !comp(bestIds[1].count, count) {
        bestIds[0] = bestIds[1]
        bestIds[1] = (id, count)
      } else if !comp(bestIds[0].count, count) {
        bestIds[0] = (id, count)
      }
    }
    return bestIds
  }

  private func combine(_ ids: InlineArray<3, (id: Int, count: Int)>) -> Int {
    return ids[0].id * ids[1].id * ids[2].id
  }

}
