import AppKit
import ArgumentParser
import Darwin
import Foundation
import FoundationModels

// Data Models

@Generable(description: "Improved text in natural US English")
struct NaturalizedText {
  @Guide(description: "The improved version that sounds more natural in US English")
  var improvedText: String
}

// Services

struct TextImprovementService {
  static func improveText(_ inputText: String, temperature: Double) async throws -> String {
    let model = SystemLanguageModel.default

    guard case .available = model.availability else {
      throw CocoaError(
        .featureUnsupported,
        userInfo: [
          NSLocalizedDescriptionKey: "Apple Intelligence not available: \(model.availability)"
        ])
    }

    let instructions = """
      You are a senior engineering manager and technical editor specializing in clear, natural US English communication.
      You will receive text wrapped in <input-text> tags and should improve its technical clarity, flow, and professional tone while preserving the
      original meaning. Focus on making technical content accessible and removing awkward phrasing common in engineering contexts.
      Please improve the text within the <input-text> tags to sound more natural in US English.
      """

    let result = try await LanguageModelSession(instructions: instructions).respond(
      to: "<input-text>\(inputText)</input-text>",
      generating: NaturalizedText.self,
      options: GenerationOptions(temperature: temperature)
    ).content
    return result.improvedText
  }
}

// Utilities

struct InputHandler {
  static func getInputText() -> String? {
    switch isatty(STDIN_FILENO) {
    case 0:  // stdin (piped input)
      return sequence(first: "", next: { _ in readLine() })
        .map { $0 }
        .joined(separator: "\n")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    default:  // TTY (clipboard)
      return NSPasteboard.general.string(forType: .string)?.trimmingCharacters(
        in: .whitespacesAndNewlines)
    }
  }
}

struct Display {
  static func separator() -> String {
    let isInteractive = isatty(STDOUT_FILENO) != 0
    guard isInteractive else {
      return String(repeating: "─", count: 72)
    }

    let defaultWidth = 72

    // Get terminal width using ioctl on Darwin systems
    var winsize = Darwin.winsize()
    let result = Darwin.ioctl(STDOUT_FILENO, TIOCGWINSZ, &winsize)
    let terminalWidth = result == 0 && winsize.ws_col > 0 ? Int(winsize.ws_col) : defaultWidth

    return "\u{001B}[38;2;128;128;128m\(String(repeating: "─", count: terminalWidth))\u{001B}[0m"
  }
}

// Main Command

@main
struct Naturalize: AsyncParsableCommand {
  @Option(
    name: .shortAndLong,
    help: "Adjust temperature for more creative (higher) or conservative (lower) output (0.0-1.0)")
  var temperature: Double = 0.9

  static let configuration = CommandConfiguration(
    commandName: "naturalize",
    abstract: "Improve text to sound more natural in US English using Apple Intelligence",
    discussion:
      "Reads text from stdin (when piped) or clipboard (when run interactively) and outputs improved version."
  )

  mutating func run() async throws {
    guard let inputText = InputHandler.getInputText(), !inputText.isEmpty else {
      throw CocoaError(
        .fileReadNoSuchFile,
        userInfo: [
          NSLocalizedDescriptionKey: "No text found in stdin or clipboard."
        ])
    }

    do {
      let improvedText = try await TextImprovementService.improveText(
        inputText, temperature: temperature)

      let isInteractive = isatty(STDOUT_FILENO) != 0
      if isInteractive {
        print("\u{001B}[1m# Your Input\u{001B}[0m")
      } else {
        print("# Your Input")
      }
      print(inputText)
      print(Display.separator())
      if isInteractive {
        print("\u{001B}[1m# Apple Intelligence Suggestion\u{001B}[0m")
      } else {
        print("# Apple Intelligence Suggestion")
      }
      print(improvedText)
    } catch {
      print("Error generating response: \(error)")
    }
  }
}
