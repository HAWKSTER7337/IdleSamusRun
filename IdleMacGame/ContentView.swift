import SwiftUI

struct Obstacle: Identifiable {
    let id = UUID()
    var xPosition: CGFloat
    let height: CGFloat
    var jumpedFor: Bool = false
    var collisionChecked: Bool = false
    var hitObstacle: Bool = false

    // Animation
    var animation: SpriteAnimation

    init(xPosition: CGFloat, height: CGFloat) {
        self.xPosition = xPosition
        self.height = height
        // Create animation instance for this obstacle
        self.animation = SpriteAnimation(
            folderName: "pillarAnimation",
            framesPerImage: 4,
            shouldLoop: true
        )
    }
}

struct ContentView: View {
    @StateObject private var player = Player(
        xPosition: 50,
        size: 30,
        baseJumpHeight: 75,
        gravity: 0.25,
        variance: 60
    )

    @StateObject private var gameScene = GameScene(
        windowWidth: 200,
        windowHeight: 150,
        obstacleSpeed: 3.2,
        obstacleWidth: 30,  
        minObstacleHeight: 8,
        maxObstacleHeight: 75
    )

    let gameTimer = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()
    let spawnTimer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                if let backgroundImage = loadBackgroundImage() {
                    Image(nsImage: backgroundImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: gameScene.windowWidth, height: gameScene.windowHeight)
                        .clipped()
                } else {
                    Color.black.opacity(0.1)
                }

                VStack(spacing: 0) {
                    // Stats display
                    HStack(spacing: 12) {
                        // Points
                        Text("Points: \(gameScene.points)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.blue.opacity(0.7))
                            .cornerRadius(8)

                        // HP
                        Text("HP: \(gameScene.hitPoints)")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(8)
                            .background(gameScene.hitPoints <= 1 ? Color.red.opacity(0.7) : Color.green.opacity(0.7))
                            .cornerRadius(8)

                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    Spacer()

                    // Game area
                    ZStack(alignment: .bottom) {
                        // Obstacles (animated pillars)
                        ForEach(gameScene.obstacles) { obstacle in
                            Group {
                                if let frameName = obstacle.animation.getCurrentFrame(),
                                   let image = loadImage(named: frameName) {
                                    Image(nsImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: gameScene.obstacleWidth, height: obstacle.height)
                                        .clipped()
                                        .position(
                                            x: obstacle.xPosition,
                                            y: gameScene.windowHeight - 50 - obstacle.height / 2
                                        )
                                } else {
                                    // Fallback to rectangle if image fails to load
                                    Rectangle()
                                        .fill(Color.red)
                                        .frame(width: gameScene.obstacleWidth, height: obstacle.height)
                                        .position(
                                            x: obstacle.xPosition,
                                            y: gameScene.windowHeight - 50 - obstacle.height / 2
                                        )
                                }
                            }
                        }

                        // Character (player sprite)
                        Group {
                            if let frameName = player.animationController.currentFrame,
                               let image = loadImage(named: frameName) {
                                Image(nsImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: player.size, height: player.size)
                                    .colorMultiply(player.isFailed ? Color.purple : Color.white)
                                    .position(
                                        x: player.xPosition,
                                        y: gameScene.windowHeight - 50 - player.size / 2 + player.jumpOffset
                                    )
                            } else {
                                // Fallback to rectangle if image fails to load
                                Rectangle()
                                    .fill(player.isFailed ? Color.purple : Color.green)
                                    .frame(width: player.size, height: player.size)
                                    .position(
                                        x: player.xPosition,
                                        y: gameScene.windowHeight - 50 - player.size / 2 + player.jumpOffset
                                    )
                            }
                        }

                        // Ground line
                        Rectangle()
                            .fill(Color.gray)
                            .frame(width: gameScene.windowWidth, height: 3)
                            .position(x: gameScene.windowWidth / 2, y: gameScene.windowHeight - 50)
                    }
                    .frame(height: 100)
                }
            }
            .frame(width: gameScene.windowWidth, height: gameScene.windowHeight)
        }
        .frame(width: gameScene.windowWidth, height: gameScene.windowHeight)
        .onAppear {
            // Link player to game scene
            gameScene.player = player
        }
        .onReceive(gameTimer) { _ in
            updateGame()
        }
        .onReceive(spawnTimer) { _ in
            gameScene.spawnObstacle()
        }
    }

    private func updateGame() {
        // Update player physics
        player.updatePhysics()

        // Update game scene (obstacles, collisions, jump decisions)
        gameScene.update()
    }

    // MARK: - Image Loading

    private func loadImage(named: String) -> NSImage? {
        // The frameName is already a full path from SpriteAnimation
        if let image = NSImage(contentsOfFile: named) {
            return image
        }

        // Debug: Print why loading failed
        print("Failed to load image at path: \(named)")
        print("   File exists: \(FileManager.default.fileExists(atPath: named))")

        return nil
    }

    private func loadBackgroundImage() -> NSImage? {
        // Try multiple paths to find the background image
        var imagePaths: [String] = []

        // Path 1: Check if Animations is in the bundle resources
        if let resourcePath = Bundle.main.resourcePath {
            imagePaths.append(resourcePath + "/Animations/Background.png")
            imagePaths.append(resourcePath + "/Background.png")
        }

        // Path 2: Development/source path
        imagePaths.append("/Users/hawkins/Code/idleMacGame/IdleMacGame/Animations/Background.png")

        for path in imagePaths {
            if FileManager.default.fileExists(atPath: path),
               let image = NSImage(contentsOfFile: path) {
                return image
            }
        }

        print("Failed to load Background.png from any of the following paths:")
        imagePaths.forEach { print("   - \($0)") }
        return nil
    }
}

#Preview {
    ContentView()
}
