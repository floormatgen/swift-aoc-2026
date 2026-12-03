import Algorithms

struct Day03: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  private var trees: [[Bool]] {
    data.split(separator: "\n").map {
      $0.map { $0 == "#" }
    }
  }

  func part1() async throws -> Int {
    let trees = self.trees
    var squares = 0

    for i in trees.indices.dropFirst() {
      for (j, tree) in trees[i].enumerated().dropFirst() where tree {

        // Travel backwards in the diagonal until a tree is found
        var x = i - 1
        var y = j - 1
        while x >= 0, y >= 0 {
          defer {
            x -= 1
            y -= 1
          }

          // Check for previous squares
          if trees[x][y], trees[i][y], trees[x][j] {
            squares += 1
          }

        }
      }
    }

    return squares
  }

  func part2() async throws -> Int {
    let trees = self.trees
    var sqaures = 0

    for i in trees.indices {
      for (j, tree) in trees[i].enumerated() where tree {
        
        // Optimisation
        let maxHeight = trees.count - i
        let maxWidth = trees[i].count - j
        
        for dy in (1...maxHeight) {
          for dx in (0...maxWidth) {
            let q0 = (i, j)
            let q1 = (i + dy, j + dx)
            let q2 = (i + dx, j - dy)
            let q3 = (i + dy + dx, j + dx - dy)

            guard trees.isValid(q0), trees.isValid(q1), trees.isValid(q2), trees.isValid(q3) else {
              continue
            }

            if trees[q0], trees[q1], trees[q2], trees[q3] {
              sqaures += 1
            }
          }
        }
      }
    }

    return sqaures
  }

}

extension [[Bool]] {
  func isValid(_ pos: (Int, Int)) -> Bool {
    return self.indices.contains(pos.0) && self[pos.0].indices.contains(pos.1)
  }
  subscript(pos: (Int, Int)) -> Bool {
    get { self[pos.0][pos.1] }
  }
}
