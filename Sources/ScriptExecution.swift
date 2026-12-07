#if os(anyAppleOS)
import Foundation
import System
#else
import FoundationEssentials
import SystemPackage
#endif

import Subprocess

struct PythonScript: RawRepresentable {
  let rawValue: String

  static var findLocation: PythonScript {
    PythonScript(rawValue: "find_location")
  }

}

struct PythonExecutionContext {
  private let venvPath: FilePath

  private init(venvPath: FilePath) {
    self.venvPath = venvPath
  }

  enum Error: Swift.Error {
    case failedToCreateVenv(TerminationStatus)
    case failedToInstallDependencies(TerminationStatus)
    case failedToFindScript(PythonScript)
    case scriptError(PythonScript, status: TerminationStatus, output: Data)
  }

  /// Prepare a ``PythonExecutionContext`` using the provided virtual environment location
  static func prepare(
    venvPath: FilePath = ".venv",
    dependencies: [String] = ["numpy"]
  ) async throws -> PythonExecutionContext {
    let fm = FileManager.default

    /// Make sure we have an absolte path
    var venvPath = venvPath
    if !venvPath.isAbsolute {
      venvPath = FilePath(fm.currentDirectoryPath).appending(venvPath.components)
    }

    /// Create the virtual environment if it doesn't exist
    let venvResult = try await run(
      .name("python3"),
      arguments: [
        "-m",
        "venv",
        venvPath.string
      ],
      output: .discarded
    )
    guard venvResult.terminationStatus.isSuccess else {
      throw Error.failedToCreateVenv(venvResult.terminationStatus)
    }

    /// Install package dependencies
    let pipResult = try await run(
      .path(venvPath.appending("bin").appending("pip")),
      arguments: Arguments([
        "install"
      ] + dependencies),
      output: .discarded,
    )
    guard pipResult.terminationStatus.isSuccess else {
      throw Error.failedToInstallDependencies(pipResult.terminationStatus)
    }

    return PythonExecutionContext(
      venvPath: venvPath
    )
  }

  private static let encoder = JSONEncoder()
  private static let decoder = JSONDecoder()

  func execute<Input: Encodable, Output: Decodable>(
    _ script: PythonScript,
    input: Input,
    decodingOutputAs outputType: Output.Type
  ) async throws -> Output {
    let bundle = Bundle.module

    /// Make sure the script exists
    guard let scriptPath = bundle.path(forResource: script.rawValue, ofType: "py", inDirectory: "Scripts").map(FilePath.init(_:)) else {
      throw Error.failedToFindScript(script)
    }

    let inputString = try String(data: Self.encoder.encode(input), encoding: .utf8)!

    /// Attempt to run the script
    let result = try await run(
      .path(venvPath.appending("bin").appending("python3")),
      arguments: [
        scriptPath.string
      ],
      input: .string(inputString),
      output: .data(limit: 16777216),
      error: .currentStandardError
    )
    guard result.terminationStatus.isSuccess else {
      throw Error.scriptError(script, status: result.terminationStatus, output: result.standardOutput)
    }

    let output = try Self.decoder.decode(Output.self, from: result.standardOutput)
    return output
  }

}
