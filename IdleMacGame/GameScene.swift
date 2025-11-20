//
//  GameScene.swift
//  IdleMacGame
//
//  Created by Claude Code
//

import SwiftUI

class GameScene: ObservableObject {
    // Game state
    @Published var obstacles: [Obstacle] = []
    @Published var points: Int = 0
    @Published var hitPoints: Int = 3
    @Published var isDead: Bool = false

    // Health system
    private let maxHP: Int = 10
    private let startingHP: Int = 3
    private let pointsPerHP: Int = 10
    private var lastHPGainedAtPoints: Int = 0

    // Scene settings
    let windowWidth: CGFloat
    let windowHeight: CGFloat
    let obstacleSpeed: CGFloat
    let obstacleWidth: CGFloat

    // Obstacle generation
    let obstacleHeightGenerator: randomValueGenerator<CGFloat>
    let minObstacleHeight: CGFloat
    let maxObstacleHeight: CGFloat

    // Reference to player
    weak var player: Player?

    init(windowWidth: CGFloat = 200,
         windowHeight: CGFloat = 150,
         obstacleSpeed: CGFloat = 3.2,
         obstacleWidth: CGFloat = 15,
         minObstacleHeight: CGFloat = 8,
         maxObstacleHeight: CGFloat = 35) {

        self.windowWidth = windowWidth
        self.windowHeight = windowHeight
        self.obstacleSpeed = obstacleSpeed
        self.obstacleWidth = obstacleWidth
        self.minObstacleHeight = minObstacleHeight
        self.maxObstacleHeight = maxObstacleHeight

        self.obstacleHeightGenerator = randomValueGenerator<CGFloat>(
            lowerBound: minObstacleHeight,
            upperBound: maxObstacleHeight
        )
    }

    // MARK: - Obstacle Management

    func spawnObstacle() {
        let randomHeight = obstacleHeightGenerator.generate()

        let obstacle = Obstacle(
            xPosition: windowWidth + 10,
            height: randomHeight
        )
        obstacles.append(obstacle)
    }

    func updateObstacles() {
        guard let player = player, !isDead else { return }

        // Move obstacles left and check collisions
        for index in obstacles.indices {
            obstacles[index].xPosition -= obstacleSpeed

            // Update obstacle animation
            obstacles[index].animation.update()

            let obstacle = obstacles[index]

            // Check if obstacle has passed off screen to the left
            if obstacle.xPosition < -20 {
                // Completely off screen - award point if no collision occurred
                if !obstacles[index].collisionChecked {
                    obstacles[index].collisionChecked = true
                    if !obstacles[index].hitObstacle {
                        addPoint()
                    }
                }
            } else if !obstacles[index].collisionChecked {
                // Obstacle still on screen - check for collision
                if player.checkCollision(with: obstacle, obstacleWidth: obstacleWidth) {
                    // Only damage if we haven't been hit by this obstacle yet
                    if !obstacles[index].hitObstacle {
                        obstacles[index].hitObstacle = true
                        takeDamage()
                    }
                }
            }
        }

        // Remove obstacles that are completely off screen
        obstacles.removeAll { $0.xPosition < -30 }
    }

    // MARK: - Health System

    private func addPoint() {
        points += 1

        // Check if player earned HP
        let currentMilestone = points / pointsPerHP
        let lastMilestone = lastHPGainedAtPoints / pointsPerHP

        if currentMilestone > lastMilestone && hitPoints < maxHP {
            hitPoints += 1
            lastHPGainedAtPoints = points
            print("HP gained! New HP: \(hitPoints)")
        }
    }

    private func takeDamage() {
        guard !isDead else { return }

        hitPoints -= 1
        print("Took damage! HP: \(hitPoints)")

        if hitPoints <= 0 {
            die()
        }
    }

    private func die() {
        guard !isDead else { return }  // Prevent multiple death calls

        isDead = true
        print("Player died! Playing death animation...")

        // Clear the purple tint
        player?.isFailed = false

        // Set death animation
        player?.animationController.setState(.dying)

        // Calculate death animation duration + 1 second
        let animationDuration = player?.animationController.getAnimationDuration(for: .dying) ?? 1.0
        let resetDelay = animationDuration + 1.0

        print("Death animation duration: \(animationDuration)s, resetting in \(resetDelay)s")

        // Reset after death animation plays + 1 second
        DispatchQueue.main.asyncAfter(deadline: .now() + resetDelay) { [weak self] in
            self?.resetGame()
        }
    }

    private func resetGame() {
        print("Resetting game...")
        points = 0
        hitPoints = startingHP
        lastHPGainedAtPoints = 0
        isDead = false
        obstacles.removeAll()

        // Reset player state
        player?.animationController.setState(.walking)
        player?.reset()
    }

    // MARK: - Jump Decision

    func checkForJumpOpportunity() {
        guard let player = player, !player.isJumping, !isDead else { return }

        // Find the nearest obstacle that we haven't jumped for yet
        guard let obstacleIndex = obstacles.firstIndex(where: { !$0.jumpedFor && $0.xPosition > player.xPosition }) else {
            return
        }

        let obstacle = obstacles[obstacleIndex]

        // Calculate optimal jump distance
        let framesToPeak: CGFloat = 15
        let optimalJumpDistance = obstacleSpeed * framesToPeak

        let distanceToObstacle = obstacle.xPosition - player.xPosition

        // Jump when obstacle is approaching the optimal distance
        if distanceToObstacle <= optimalJumpDistance + 10 && distanceToObstacle > optimalJumpDistance - 10 {
            obstacles[obstacleIndex].jumpedFor = true
            player.performJump()
        }
    }

    // MARK: - Game Loop

    func update() {
        updateObstacles()
        checkForJumpOpportunity()
    }
}
