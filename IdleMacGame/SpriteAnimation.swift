//
//  SpriteAnimation.swift
//  IdleMacGame
//
//  Created by Claude Code
//

import SwiftUI

class SpriteAnimation {
    let name: String
    private var frameNames: [String] = []
    private var currentFrameIndex: Int = 0
    private var frameCounter: Int = 0

    // Animation settings
    var framesPerImage: Int  // How many game frames to show each sprite frame
    var shouldLoop: Bool     // Whether to loop back to start

    init(folderName: String, framesPerImage: Int = 3, shouldLoop: Bool = true) {
        self.name = folderName
        self.framesPerImage = framesPerImage
        self.shouldLoop = shouldLoop
        loadSprites(from: folderName)
    }

    // MARK: - Loading Sprites

    private func loadSprites(from folderName: String) {
        // Try multiple paths to find the animations
        var animationPath: String?

        // Path 1: Check if Animations is in the bundle resources
        if let resourcePath = Bundle.main.resourcePath {
            let path1 = resourcePath + "/Animations/" + folderName
            if FileManager.default.fileExists(atPath: path1) {
                animationPath = path1
                print("Found animations at: \(path1)")
            }
        }

        // Path 2: Check if animation folder is directly in resources
        if animationPath == nil {
            if let path2 = Bundle.main.resourcePath?.appending("/\(folderName)") {
                if FileManager.default.fileExists(atPath: path2) {
                    animationPath = path2
                    print("Found animations at: \(path2)")
                }
            }
        }

        // Path 3: Development/source path
        if animationPath == nil {
            let path3 = "/Users/hawkins/Code/idleMacGame/IdleMacGame/Animations/\(folderName)"
            if FileManager.default.fileExists(atPath: path3) {
                animationPath = path3
                print("Found animations at development path: \(path3)")
            }
        }

        guard let finalPath = animationPath else {
            print("❌ ERROR: Could not find animation folder: \(folderName)")
            print("Searched in Bundle.main.resourcePath: \(Bundle.main.resourcePath ?? "nil")")
            return
        }

        do {
            let fileManager = FileManager.default
            let files = try fileManager.contentsOfDirectory(atPath: finalPath)

            // Filter for PNG files
            let spriteFiles = files.filter { $0.hasSuffix(".png") }

            // Sort by sprite number
            let sortedFiles = spriteFiles.sorted { file1, file2 in
                let num1 = extractSpriteNumber(from: file1)
                let num2 = extractSpriteNumber(from: file2)
                return num1 < num2
            }

            // Store full absolute paths
            frameNames = sortedFiles.map { finalPath + "/\($0)" }

            print("✅ Loaded \(frameNames.count) frames for animation: \(folderName)")
            if frameNames.count > 0 {
                print("   First frame: \(frameNames[0])")
            }
        } catch {
            print("❌ Error loading sprites from \(folderName): \(error)")
        }
    }

    private func extractSpriteNumber(from filename: String) -> Int {
        // Extract number from "sprite_123.png"
        let components = filename.replacingOccurrences(of: "sprite_", with: "")
            .replacingOccurrences(of: ".png", with: "")
        return Int(components) ?? 0
    }

    // MARK: - Animation Control

    func update() {
        guard !frameNames.isEmpty else { return }

        frameCounter += 1

        if frameCounter >= framesPerImage {
            frameCounter = 0

            if shouldLoop {
                // Loop back to start
                currentFrameIndex = (currentFrameIndex + 1) % frameNames.count
            } else {
                // Don't loop - stay on last frame
                if currentFrameIndex < frameNames.count - 1 {
                    currentFrameIndex += 1
                }
            }
        }
    }

    func reset() {
        currentFrameIndex = 0
        frameCounter = 0
    }

    func getCurrentFrame() -> String? {
        guard !frameNames.isEmpty else {
            print("⚠️ Warning: No frames loaded for animation: \(name)")
            return nil
        }
        return frameNames[currentFrameIndex]
    }

    var frameCount: Int {
        return frameNames.count
    }

    // Calculate total animation duration in seconds
    func getAnimationDuration() -> TimeInterval {
        let totalFrames = frameNames.count * framesPerImage
        let frameRate: TimeInterval = 0.02  // 50 FPS (game timer rate)
        return TimeInterval(totalFrames) * frameRate
    }
}
