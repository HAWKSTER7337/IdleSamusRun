//
//  AnimationController.swift
//  IdleMacGame
//
//  Created by Claude Code
//

import SwiftUI

enum AnimationState: String {
    case walking
    case jumping
    case idle
    case dying

    var folderName: String {
        switch self {
        case .walking: return "walkingAnimation"
        case .jumping: return "jumpingAnimation"
        case .idle: return "idleAnimation"
        case .dying: return "dyingAnimation"
        }
    }
}

class AnimationController: ObservableObject {
    @Published var currentFrame: String?

    private var animations: [AnimationState: SpriteAnimation] = [:]
    private var currentState: AnimationState = .walking
    private var previousState: AnimationState = .walking

    // Animation timing - adjustable frame rates
    var walkingAnimationSpeed: Int = 4  // Show each frame for 4 game ticks
    var jumpingAnimationSpeed: Int = 4  // Show each frame for 4 game ticks
    var dyingAnimationSpeed: Int = 9    // Show each frame for 5 game ticks (slower death)

    init() {
        loadAnimations()
    }

    // MARK: - Loading

    private func loadAnimations() {
        // Load only the animations we're using for now
        animations[.walking] = SpriteAnimation(
            folderName: AnimationState.walking.folderName,
            framesPerImage: walkingAnimationSpeed
        )

        animations[.jumping] = SpriteAnimation(
            folderName: AnimationState.jumping.folderName,
            framesPerImage: jumpingAnimationSpeed
        )

        animations[.dying] = SpriteAnimation(
            folderName: AnimationState.dying.folderName,
            framesPerImage: dyingAnimationSpeed,
            shouldLoop: false  // Don't loop death animation
        )

        // Set initial frame
        currentFrame = animations[.walking]?.getCurrentFrame()
    }

    // MARK: - Animation Control

    func setState(_ newState: AnimationState) {
        guard newState != currentState else { return }

        previousState = currentState
        currentState = newState

        // Reset the new animation to start from the beginning
        animations[currentState]?.reset()

        // Update frame rate if it changed
        updateFrameRates()
    }

    func update() {
        // Update the current animation
        animations[currentState]?.update()

        // Get the current frame
        currentFrame = animations[currentState]?.getCurrentFrame()
    }

    private func updateFrameRates() {
        // Apply current frame rates to animations
        animations[.walking]?.framesPerImage = walkingAnimationSpeed
        animations[.jumping]?.framesPerImage = jumpingAnimationSpeed
        animations[.dying]?.framesPerImage = dyingAnimationSpeed
    }

    // MARK: - State Queries

    func getCurrentState() -> AnimationState {
        return currentState
    }

    // Get duration of a specific animation
    func getAnimationDuration(for state: AnimationState) -> TimeInterval {
        return animations[state]?.getAnimationDuration() ?? 0.0
    }
}
