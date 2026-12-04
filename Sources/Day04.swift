import Algorithms

struct Day04: AdventDay {
  var data: String
  
  typealias Color = Day02.Waypoint
  typealias Barcode = [Color?]
  
  var barcodes: [Barcode] {
    data.split(separator: "\n").map {
      $0.map(Color.init)
    }
  }
  
  func part1() async throws -> Int {
    return barcodes.reduce(into: 0) { $0 += minInstructions(for: $1) }
  }
  
  func part2() async throws -> Int {
    return minInstructions(for: barcodes.reduce(into: [Color?](), +=))
  }
  
  func minInstructions(for barcode: Barcode) -> Int {
    
    /// Test all possible chunk lengths
    chunkLoop: for chunkLength in (1..<barcode.count) {
      
      /// Store information about the chunk
      /// - This stores the allowed colors for each cell
      /// - If a cell is marked with `?`, `nil` is used as any color is allowed
      /// - This will be updated for each chunk if necessary
      var chunkInfo = [Color?](repeating: nil, count: chunkLength)
      
      /// Fill ``chunkInfo`` with allowed colors from the first chunk
      for (i, c) in barcode.prefix(chunkLength).enumerated() {
        chunkInfo[i] = c
      }
      
      /// Make sure other chunks in the barcode match the pattern
      /// - Other chunks are allowed to refine unknown colors
      var nextChunkStart = chunkLength
      while nextChunkStart < barcode.count {
        defer { nextChunkStart += chunkLength }
        
        /// Check if the chunk matches
        /// - Make sure we don't read outside of the barcode's bounds
        let checkLength = min(chunkLength, barcode.count - nextChunkStart)
        for i in (0..<checkLength) {
          let c = barcode[nextChunkStart + i]
          
          /// If the slot can contain any color, ignore it
          guard c != nil else { continue }
          
          /// Check if we have a direct match
          guard c != chunkInfo[i] else { continue }
          
          /// If we do not, make sure the chunk is has an empty slot
          guard chunkInfo[i] == nil else { continue chunkLoop }
          
          /// Update the chunk info to reflect the new constraint
          chunkInfo[i] = c
        }
        
      }
      
      /// If we reach this point, the chunk is valid
      return chunkLength
    }
    
    return barcode.count
  }
}
