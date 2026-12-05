import Algorithms
import Collections

struct Day05: AdventDay {
  var data: String
  
  enum Button: Equatable {
    case append(String)
    case multiply(Int)
    case divide(Int)
    case mapping(from: String, to: String)
    case octal
    case backspace
    
    init?<S: StringProtocol>(from buttonString: S) where S.SubSequence == Substring {
      
      /// Make sure the button has the layout we expect
      guard buttonString.first == "[", buttonString.last == "]", buttonString.count >= 3 else {
        return nil
      }
      
      /// Octal and backspace buttons have a fixed representation
      if buttonString == "[oct]" {
        self = .octal
        return
      } else if buttonString == "[bksp]" {
        self = .backspace
        return
      }
      
      /// Remove the braces to handle other cases
      let buttonData = buttonString.dropFirst().dropLast()
      
      /// If the button starts with `*` or `/`, we know it has to be a multiplication or division
      if buttonData.first == "*" {
        self = .multiply(Int(buttonData.dropFirst())!)
        return
      } else if buttonData.first == "/" {
        self = .divide(Int(buttonData.dropFirst())!)
        return
      }
      
      /// If the button contains an arrow, it s a mapping
      if let arrowRange = buttonData.firstMatch(of: /->/)?.range {
        self = .mapping(
          from: String(buttonData[..<arrowRange.lowerBound]),
          to: String(buttonData[arrowRange.upperBound...]))
        return
      }
      
      /// Otherwise assume it is a digit
      self = .append(String(buttonData))
    }
  }
  
  enum Mode {
    case pressCount(Int)
    case lengthLimit(Int)
  }
  
  var buttons: [Button] {
    data
      .replacingOccurrences(of: "\n", with: "")
      .split(separator: " ")
      .compactMap(Button.init(from:))
  }
  
  func part1() async throws -> Int {
    let buttons = self.buttons
    return computeSum(using: buttons, mode: .pressCount(3))
  }
  
  func part2() async throws -> Int {
    let buttons = self.buttons
    return computeSum(using: buttons,  mode: .lengthLimit(4))
  }
  
  private func computeSum(
    using buttons: some Collection<Button>,
    mode: Mode
  ) -> Int {
    var sum = 0
    
    var seen = Set<String>()
    var stack = Deque<(String, Mode)>()
    
    stack.append(("0", mode))
    seen.insert("0")
    
    /// The stack is too small for DFS oops
    outer: repeat {
      let (current, mode) = stack.popLast()!
      let currentInt = Int(current)!
      
      @inline(always)
      func visit(_ new: String) {
        switch mode {
        case .lengthLimit(let limit):
          
          /// Make sure the new number is below the limit
          guard new.count <= limit else { return }
          
          /// Make sure we haven't already seen the number
          guard !seen.contains(new) else { return }
          
          /// Mark the number is seen and update sum
          seen.insert(new)
          sum += Int(new)!
          
          /// Explore the node
          stack.append((new, mode))
          
        case .pressCount(var left):
          assert(left > 0)
          left -= 1
          
          /// Add the number to ``seen`` and update sum, if not seen already
          if seen.insert(new).inserted {
            sum += Int(new)!
          }
          
          stack.append((new, .pressCount(left)))
        }
      }
      
      @inline(always)
      func visit(_ new: Int) {
        visit(String(new))
      }
      
      /// Check if we have reached a terminal state
      switch mode {
      case .pressCount(let left) where left == 0:
        /// Stop pressing buttons if we have run out
        continue outer
      case .pressCount:
        break
      case .lengthLimit(let limit):
        assert(current.count <= limit)
        assert(seen.contains(current))
      }
      
      /// Try applying each button
      for button in buttons {
        switch button {
        case .append(let d):
          if current == "0" {
            visit(d)
          } else {
            visit(current + d)
          }
        case .multiply(let n):
          visit(currentInt * n)
        case .divide(let n):
          visit(currentInt / n)
        case .mapping(let from, let to):
          visit(current.replacingOccurrences(of: from, with: to))
        case .octal:
          visit(String(currentInt, radix: 8))
        case .backspace:
          var newString = String(current.dropLast())
          if newString.isEmpty { newString = "0" }
          visit(newString)
        }
      }
      
    } while !stack.isEmpty
    
    return sum
  }
}
