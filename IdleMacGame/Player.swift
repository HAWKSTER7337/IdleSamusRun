//
//  Player.swift
//  IdleMacGame
//
//  Created by Claude Code
//

import SwiftUI

class Player: ObservableObject {
    // Position and size
    @Published var xPosition: CGFloat
    @Published var jumpOffset: CGFloat = 0
    let size: CGFloat

    // Jump physics
    @Published var isJumping: Bool = false
    private var jumpVelocity: CGFloat = 0
    private var jumpTime: CGFloat = 0

    // Visual state
    @Published var isFailed: Bool = false
    private var failedFrames: Int = 0

    // Animation
    @Published var animationController: AnimationController

    // Jump settings
    let baseJumpHeight: CGFloat
    let gravity: CGFloat
    let jumpHeightVarianceGenerator: randomValueGenerator<CGFloat>

    init(xPosition: CGFloat, size: CGFloat, baseJumpHeight: CGFloat = 50, gravity: CGFloat = 0.25, variance: CGFloat = 0) {
        self.xPosition = xPosition
        self.size = size
        self.baseJumpHeight = baseJumpHeight
        self.gravity = gravity

        let lowerBound = variance >= baseJumpHeight ? -baseJumpHeight : -variance
        self.jumpHeightVarianceGenerator = randomValueGenerator<CGFloat>(lowerBound: lowerBound, upperBound: variance)

        // Initialize animation controller
        self.animationController = AnimationController()
    }

    // MARK: - Jump Methods

    func performJump() {
        guard !isJumping else { return }

        isJumping = true
        jumpTime = 0

        // Calculate jump height with random variance
        let variance = jumpHeightVarianceGenerator.generate()
        let actualJumpHeight = baseJumpHeight + variance

        // Calculate initial upward velocity based on desired max jump height
        // Using physics: v0 = sqrt(2 * gravity * height)
        // Negative because upward in our coordinate system
        jumpVelocity = -sqrt(2 * gravity * actualJumpHeight)
    }

    // MARK: - Update Methods

    func updatePhysics() {
        // Don't apply physics during death animation
        if animationController.getCurrentState() == .dying {
            // Freeze the player in place
            jumpVelocity = 0
            isJumping = false

            // Just update animation, no physics
            updateAnimation()
            return
        }

        // Update jump physics
        if isJumping {
            jumpTime += 1

            // Apply gravity (positive = downward)
            jumpVelocity += gravity

            // Update position
            jumpOffset += jumpVelocity

            // Check if landed
            if jumpOffset >= 0 {
                jumpOffset = 0
                jumpVelocity = 0
                isJumping = false
                jumpTime = 0

                // Switch back to walking animation
                animationController.setState(.walking)
            }
        }

        // Handle purple flash countdown
        if isFailed {
            failedFrames += 1
            if failedFrames > 10 { // Flash for ~10 frames (0.2 seconds)
                isFailed = false
                failedFrames = 0
            }
        }

        // Update animation
        updateAnimation()
    }

    private func updateAnimation() {
        // Don't change animation if dying
        if animationController.getCurrentState() == .dying {
            animationController.update()
            return
        }

        // Set animation state based on player state
        if isJumping && animationController.getCurrentState() != .jumping {
            animationController.setState(.jumping)
        } else if !isJumping && animationController.getCurrentState() != .walking {
            animationController.setState(.walking)
        }

        // Update the animation frame
        animationController.update()
    }

    // MARK: - Collision Detection

    func checkCollision(with obstacle: Obstacle, obstacleWidth: CGFloat) -> Bool {
        // Only check collision when obstacle is AT or PAST the player position
        let obsticleToFarForward = obstacle.xPosition > xPosition + 5
        let obsticleToFarBehind = obstacle.xPosition < xPosition - 30
        if obsticleToFarBehind || obsticleToFarForward { return false }

        // Player rectangle (in ground-relative coordinates, where ground = 0)
        let charLeft = xPosition - size / 2
        let charRight = xPosition + size / 2
        let charBottom = -jumpOffset  // Height of bottom edge from ground (0 on ground, 50 at peak)
        let charTop = charBottom + size  // Height of top edge

        // Obstacle rectangle (in ground-relative coordinates)
        let halfOfObstacleWidth: CGFloat = obstacleWidth / 2.0
        let obsLeft = obstacle.xPosition - halfOfObstacleWidth
        let obsRight = obstacle.xPosition + halfOfObstacleWidth
        let obsBottom: CGFloat = 0  // On the ground
        let obsTop = obstacle.height

        // Check for AABB (Axis-Aligned Bounding Box) collision
        let xOverlap = charRight > obsLeft && charLeft < obsRight
        let yOverlap = charTop > obsBottom && charBottom < obsTop

        if xOverlap && yOverlap {
            // Collision detected!
            isFailed = true
            return true
        }

        return false
    }

    // MARK: - Reset

    func reset() {
        jumpOffset = 0
        jumpVelocity = 0
        isJumping = false
        jumpTime = 0
        isFailed = false
        failedFrames = 0
    }

    // MARK: - Computed Properties

    var bottomHeight: CGFloat {
        return -jumpOffset
    }
}
