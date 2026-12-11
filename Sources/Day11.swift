import Algorithms
import RegexBuilder

struct Day11: AdventDay {
  var data: String
  
  struct Instruction {
    
    enum Action: Character {
      case add      = "+"
      case subtract = "-"
    }
    
    enum Condition {
      case lessThan(Int)
      case greaterThan(Int)
    }
    
    let action: Action
    let operand: Int
    let condition: Condition?
    
    init(action: Action, operand: Int, condition: Condition?) {
      self.action = action
      self.operand = operand
      self.condition = condition
    }
    
    init?<S: StringProtocol>(from string: S) where S.SubSequence == Substring {
      let components = string.split(separator: " ")
      
      /// General checks
      guard (components.count == 5 || components.count == 9),
            components[0] == "acc",
            components[1] == "=",
            let action = Action(rawValue: components[3].first ?? " ") else { return nil }
      
      let operand: Int
      let condition: Condition?
      
      switch action {
      case .add:
        guard components[2] == "acc", let n = Int(components[4]) else { return nil }
        operand = n
      case .subtract:
        guard let n = Int(components[2]), components[4] == "acc" else { return nil }
        operand = n
      }
      
      /// Check for condition
      if components.count == 9 {
        guard let n = Int(components[8]) else { return nil }
        switch components[7] {
        case ">":
          condition = .greaterThan(n)
        case "<":
          condition = .lessThan(n)
        default:
          return nil
        }
      } else {
        condition = nil
      }
      
      self.init(action: action, operand: operand, condition: condition)
    }
    
    func apply(to value: inout Int) {
      
      /// If there is a condition, check if it is valid
      if let condition {
        switch condition {
        case .greaterThan(let v):
          if value <= v { return }
        case .lessThan(let v):
          if value >= v { return }
        }
      }
      
      /// Otherwise apply the transform
      switch action {
      case .add:
        value += operand
      case .subtract:
        value = operand - value
      }
      
    }
    
  }
  
  var instructions: [Instruction] {
    data.split(separator: "\n").map {
      Instruction(from: $0)!
    }
  }
  
  func part1() async throws -> Int {
    var value = 2026
    
    for instruction in instructions {
      instruction.apply(to: &value)
    }
    
    return value
  }
  
}
