//
//  GameScene.swift
//  Project11
//
//  Created by Jacob Kappler on 12/6/25.
//

import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    unowned let gameState: GameState
    
    init(size: CGSize, gameState: GameState) {
        self.gameState = gameState
        super.init(size: size)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var spinMeterBar: SKSpriteNode!
    var spinMeterKnob: SKSpriteNode!

    var spinValue: CGFloat = 0   // -1.0 ... 1.0
    var isAdjustingSpin = false
    
    var scoreLabel: SKLabelNode!
    
    func updateScoreLabel() {
        scoreLabel.text = "Score: \(gameState.score)"
    }
    
    var ballLabel: SKLabelNode!
    
    var ballCount = 10 {
        didSet {
            ballLabel.text = "Balls remaining: \(ballCount)"
        }
    }
    
    let balls = ["ballRed", "ballBlue", "ballCyan", "ballGreen", "ballYellow", "ballGrey", "ballPurple"]
    
    var boxLabel: SKLabelNode!
    
    var boxCount = 80 {
        didSet {
            boxLabel.text = "Boxes remaining: \(boxCount)"
        }
    }
    
    override func didMove(to view: SKView) {
        let background = SKSpriteNode(imageNamed: "background.jpg")
        background.position = CGPoint(x: 512, y: 384)
        background.blendMode = .replace
        background.zPosition = -2
        addChild(background)
        
        let size = CGSize(width: 1024, height: 4)
        let dropHeightLine = SKSpriteNode(color: UIColor.systemMint, size: size)
        dropHeightLine.position = CGPoint(x: 512, y: 580)
        dropHeightLine.zPosition = -1
        dropHeightLine.alpha = 0.6
        addChild(dropHeightLine)
        
        physicsWorld.contactDelegate = self
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame)
        
        makeBouncer(at: CGPoint(x: 0, y: 0))
        makeBouncer(at: CGPoint(x: 256, y: 0))
        makeBouncer(at: CGPoint(x: 512, y: 0))
        makeBouncer(at: CGPoint(x: 768, y: 0))
        makeBouncer(at: CGPoint(x: 1024, y: 0))
        
        makeSlot(at: CGPoint(x: 128, y: 0), isGood: true)
        makeSlot(at: CGPoint(x: 384, y: 0), isGood: false)
        makeSlot(at: CGPoint(x: 640, y: 0), isGood: true)
        makeSlot(at: CGPoint(x: 896, y: 0), isGood: false)
        
        scoreLabel = SKLabelNode(fontNamed: "Chalkduster")
        scoreLabel.text = "Score: \(gameState.score)"
        scoreLabel.horizontalAlignmentMode = .right
        scoreLabel.position = CGPoint(x: 980, y: 720)
        addChild(scoreLabel)
        
        ballLabel = SKLabelNode(fontNamed: "Chalkduster")
        ballLabel.text = "Balls remaining: \(ballCount)"
        ballLabel.horizontalAlignmentMode = .left
        ballLabel.position = CGPoint(x: 40, y: 660)
        addChild(ballLabel)
        
        boxLabel = SKLabelNode(fontNamed: "Chalkduster")
        boxLabel.text = "Boxes remaining: \(boxCount)"
        boxLabel.horizontalAlignmentMode = .center
        boxLabel.position = CGPoint(x: 820, y: 640)
        addChild(boxLabel)
        
        createSpinMeter()
        
        startGame()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if ballCount <= 0 {
            gameState.endGame()
            startGame()
            return
        }
        if let touch = touches.first {
            let location = touch.location(in: self)
            if spinMeterKnob.contains(location) {
                    isAdjustingSpin = true
                    return
                }
            if location.y > 580 && location.y < 710 {
                let ball = SKSpriteNode(imageNamed: balls.randomElement()!)
                ball.physicsBody = SKPhysicsBody(circleOfRadius: ball.size.width / 2.0)
                ball.physicsBody!.contactTestBitMask = ball.physicsBody!.collisionBitMask
                if gameState.level == "Regular" {
                    ball.physicsBody?.restitution = 0.91
                } else if gameState.level == "Little Bounce" {
                    ball.physicsBody?.restitution = 0.7
                }
                let maxSpin: CGFloat = 100.0
                ball.physicsBody?.angularVelocity = spinValue * maxSpin
                ball.position = location
                ball.name = "ball"
                
                ballCount -= 1
                addChild(ball)
            }
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isAdjustingSpin,
              let touch = touches.first else { return }

        let location = touch.location(in: self)

        let halfWidth = spinMeterBar.size.width / 2
        let minX = spinMeterBar.position.x - halfWidth
        let maxX = spinMeterBar.position.x + halfWidth

        let clampedX = min(max(location.x, minX), maxX)
        spinMeterKnob.position.x = clampedX

        // Normalize to -1...1
        spinValue = (clampedX - spinMeterBar.position.x) / halfWidth
    }
    
    func makeBouncer(at position: CGPoint) {
        let bouncer = SKSpriteNode(imageNamed: "bouncer")
        bouncer.position = position
        bouncer.physicsBody = SKPhysicsBody(circleOfRadius: bouncer.size.width / 2.0)
        bouncer.physicsBody?.isDynamic = false
        addChild(bouncer)
    }
    
    override func update(_ currentTime: TimeInterval) {
        for case let ball as SKSpriteNode in children where ball.name == "ball" {
            if let body = ball.physicsBody {
                let liftStrength: CGFloat = 0.8
                let lift = body.angularVelocity * liftStrength
                body.applyForce(CGVector(dx: lift, dy: 0))
            }
        }
    }
    
    func makeSlot(at position: CGPoint, isGood: Bool) {
        var slotBase: SKSpriteNode
        var slotGlow: SKSpriteNode
        
        if isGood {
            slotBase = SKSpriteNode(imageNamed: "slotBaseGood")
            slotGlow = SKSpriteNode(imageNamed: "slotGlowGood")
            slotBase.name = "good"
        } else {
            slotBase = SKSpriteNode(imageNamed: "slotBaseBad")
            slotGlow = SKSpriteNode(imageNamed: "slotGlowBad")
            slotBase.name = "bad"
        }
        
        slotBase.position = position
        slotGlow.position = position
        
        slotBase.physicsBody = SKPhysicsBody(rectangleOf: slotBase.size)
        slotBase.physicsBody?.isDynamic = false
        
        addChild(slotBase)
        addChild(slotGlow)
        
        let spin = SKAction.rotate(byAngle: .pi, duration: 12)
        let spinForever = SKAction.repeatForever(spin)
        slotGlow.run(spinForever)
    }
    
    func collisionBetween(ball: SKNode, object: SKNode) {
        let originalName = object.name ?? ""
        
        if object.name == "good" {
            destroy(ball: ball)
            gameState.score += 10
            updateScoreLabel()
        } else if object.name == "bad" {
            destroy(ball: ball)
            gameState.score -= 10
            updateScoreLabel()
        } else if object.name == "box" {
            object.physicsBody = nil
            object.name = "boxDestroyed"
            boxCount -= 1
            gameState.score += 1
            updateScoreLabel()
            
            if let hits = ball.userData?["hits"] as? Int {
                ball.userData?["hits"] = hits + 1
            } else {
                ball.userData = ["hits": 1]
            }
            
            showBallHits(ball)
            
            explodeBox(object, originalType: originalName)
        } else if object.name == "strongBox" {
            if let hits = ball.userData?["hits"] as? Int {
                ball.userData?["hits"] = hits + 1
            } else {
                ball.userData = ["hits": 1]
            }
            
            showBallHits(ball)
            
            if var health = object.userData?["health"] as? Int {
                health -= 1
                object.userData?["health"] = health

                // Change appearance based on remaining health
                updateStrongBoxAppearance(object, health: health)

                if health <= 0 {
                    destroyBox(object, ball: ball, points: 5, launchPower: 80, extraBalls: 0) // more reward
                }
            }
        } else if object.name == "ultraStrongBox" {
            if let hits = ball.userData?["hits"] as? Int {
                ball.userData?["hits"] = hits + 1
            } else {
                ball.userData = ["hits": 1]
            }
            
            showBallHits(ball)
            
            if var health = object.userData?["health"] as? Int {
                health -= 1
                object.userData?["health"] = health

                // Change appearance based on remaining health
                updateUltraStrongBoxAppearance(object, health: health)

                if health <= 0 {
                    destroyBox(object, ball: ball, points: 10, launchPower: 135, extraBalls: 0) // more reward
                }
            }
        } else if object.name == "extraBallsBox" {
            if let hits = ball.userData?["hits"] as? Int {
                ball.userData?["hits"] = hits + 1
            } else {
                ball.userData = ["hits": 1]
            }
            
            showBallHits(ball)
            
            if var health = object.userData?["health"] as? Int {
                health -= 1
                object.userData?["health"] = health

                // Change appearance based on remaining health
                extraBallsBoxAppearance(object, health: health)

                if health <= 0 {
                    destroyBox(object, ball: ball, points: 20, launchPower: 160, extraBalls: 1) // more reward
                }
            }
        }
    }
    
    func destroyBox(_ box: SKNode, ball: SKNode, points: Int, launchPower: CGFloat, extraBalls: Int) {
        let originalName = box.name
        box.physicsBody = nil
        box.name = "boxDestroyed"
        boxCount -= 1
        gameState.score += points
        updateScoreLabel()
        ballCount += extraBalls
        
        showPoints(points, at: box.position, message: "+\(points) Points")

        if let hits = ball.userData?["hits"] as? Int {
            ball.userData?["hits"] = hits + 1
        } else {
            ball.userData = ["hits": 1]
        }
        
        if let body = ball.physicsBody {
            body.applyImpulse(CGVector(dx: 0, dy: launchPower))
        }
        explodeBox(box, originalType: originalName)
    }

    func updateStrongBoxAppearance(_ box: SKNode, health: Int) {
        if let sprite = box as? SKSpriteNode {
            switch health {
            case 2:
                sprite.color = .blue
                sprite.alpha = 0.7
            case 1:
                sprite.color = .blue
                sprite.alpha = 0.4
            default:
                sprite.color = .blue
                sprite.alpha = 0.1
            }
        }
    }
    
    func updateUltraStrongBoxAppearance(_ box: SKNode, health: Int) {
        if let sprite = box as? SKSpriteNode {
            switch health {
            case 4:
                sprite.color = .green
                sprite.alpha = 0.8
            case 3:
                sprite.color = .green
                sprite.alpha = 0.6
            case 2:
                sprite.color = .green
                sprite.alpha = 0.4
            case 1:
                sprite.color = .green
                sprite.alpha = 0.2
            default:
                sprite.color = .green
                sprite.alpha = 0.2
            }
        }
    }
    
    func extraBallsBoxAppearance(_ box: SKNode, health: Int) {
        if let sprite = box as? SKSpriteNode {
            switch health {
            case 6:
                sprite.color = .orange
                sprite.alpha = 0.85
            case 5:
                sprite.color = .orange
                sprite.alpha = 0.72
            case 4:
                sprite.color = .orange
                sprite.alpha = 0.6
            case 3:
                sprite.color = .orange
                sprite.alpha = 0.5
            case 2:
                sprite.color = .orange
                sprite.alpha = 0.4
            case 1:
                sprite.color = .orange
                sprite.alpha = 0.3
            default:
                sprite.color = .orange
                sprite.alpha = 0.2
            }
        }
    }

    
    func destroy(ball: SKNode) {
        if boxCount == 0 {
            gameState.score += 100
            updateScoreLabel()
        }
        if let hits = ball.userData?["hits"] as? Int {
            if hits > 10 && hits <= 20 {
                let bonus = 2 * (hits - 10)
                gameState.score += bonus
                updateScoreLabel()
                showPoints(bonus, at: ball.position, message: "+\(bonus) Combo")
            } else if hits > 20 && hits <= 30 {
                let bonus = 1 * (hits - 20) + 2 * (hits - 10)
                gameState.score += bonus
                updateScoreLabel()
                showPoints(bonus, at: ball.position, message: "+\(bonus) Combo")
            } else if hits > 30 && hits <= 40 {
                let bonus = 2 * (hits - 30) + 1 * (hits - 20) + 2 * (hits - 10)
                gameState.score += bonus
                updateScoreLabel()
                showPoints(bonus, at: ball.position, message: "+\(bonus) Combo")
            } else if hits > 40 && hits <= 50 {
                let bonus = 2 * (hits - 40) + 2 * (hits - 30) + 1 * (hits - 20) + 2 * (hits - 10)
                gameState.score += bonus
                updateScoreLabel()
                showPoints(bonus, at: ball.position, message: "+\(bonus) Combo")
            } else if hits > 50 {
                let bonus = 3 * (hits - 50) + 2 * (hits - 40) + 2 * (hits - 30) + 1 * (hits - 20) + 2 * (hits - 10)
                gameState.score += bonus
                updateScoreLabel()
                showPoints(bonus, at: ball.position, message: "+\(bonus) Combo")
            }
        }

        
        if let fireParticles = SKEmitterNode(fileNamed: "FireParticles") {
            fireParticles.position = ball.position
            addChild(fireParticles)
        }
        
        ball.removeFromParent()
    }
    
    func showPoints(_ points: Int, at position: CGPoint, message: String) {
        let label = SKLabelNode(fontNamed: "Chalkduster")
        label.text = message
        label.fontSize = 24
        label.position = position
        label.zPosition = 20
        addChild(label)

        let moveUp = SKAction.moveBy(x: 0, y: 40, duration: 0.8)
        let fadeOut = SKAction.fadeOut(withDuration: 0.8)
        let remove = SKAction.removeFromParent()
        label.run(SKAction.sequence([.group([moveUp, fadeOut]), remove]))
    }

    
    func didBegin(_ contact: SKPhysicsContact) {
        guard let nodeA = contact.bodyA.node else { return }
        guard let nodeB = contact.bodyB.node else { return }
        
        if nodeA.name == "ball" {
            collisionBetween(ball: nodeA, object: nodeB)
        } else if nodeB.name == "ball" {
            collisionBetween(ball: nodeB, object: nodeA)
        }
    }
    
    func makeBox(at position: CGPoint) {
        let size = CGSize(width: Int.random(in: 16...128), height: 16)
        let box = SKSpriteNode(color: UIColor.red, size: size)
        box.zRotation = CGFloat.random(in: 0...3)
        box.position = position

        box.physicsBody = SKPhysicsBody(rectangleOf: box.size)
        box.physicsBody?.isDynamic = false
        box.name = "box"
        addChild(box)
    }
    
    func makeStrongBox(at position: CGPoint) {
        let size = CGSize(width: Int.random(in: 24...128), height: 16)
        let box = SKSpriteNode(color: UIColor.blue, size: size)
        box.zRotation = CGFloat.random(in: 0...3)
        box.position = position

        box.physicsBody = SKPhysicsBody(rectangleOf: box.size)
        box.physicsBody?.isDynamic = false
        box.name = "strongBox"
        
        box.userData = ["health": 3]
        
        addChild(box)
    }
    
    func makeUltraStrongBox(at position: CGPoint) {
        let size = CGSize(width: Int.random(in: 32...128), height: 16)
        let box = SKSpriteNode(color: UIColor.green, size: size)
        box.zRotation = CGFloat.random(in: 0...3)
        box.position = position

        box.physicsBody = SKPhysicsBody(rectangleOf: box.size)
        box.physicsBody?.isDynamic = false
        box.name = "ultraStrongBox"
        
        box.userData = ["health": 5]

        addChild(box)
    }
    
    func makeExtraBallsBox(at position: CGPoint) {
        let size = CGSize(width: Int.random(in: 42...128), height: 16)
        let box = SKSpriteNode(color: UIColor.orange, size: size)
        box.zRotation = CGFloat.random(in: 0...3)
        box.position = position

        box.physicsBody = SKPhysicsBody(rectangleOf: box.size)
        box.physicsBody?.isDynamic = false
        box.name = "extraBallsBox"
        
        box.userData = ["health": 7]

        addChild(box)
    }
    
    func startGame() {
        for node in children {
            if node.name == "box" || node.name == "strongBox" || node.name == "ultraStrongBox" || node.name == "extraBallsBox" || node.name == "ball" {
                node.removeFromParent()
            }
        }
        
        var boxes = Int.random(in: 75...85)
        let randomExtraBoxes = Int.random(in: 0...10)
        if randomExtraBoxes == 0 {
            boxes += 5
        } else if randomExtraBoxes == 1 || randomExtraBoxes == 2 {
            boxes += 3
        } else if randomExtraBoxes == 3 || randomExtraBoxes == 4 || randomExtraBoxes == 5 {
            boxes += 1
        }
        
        for _ in 0..<boxes {
            let x = Int.random(in: 30...994)
            let y = Int.random(in: 150...550)
            makeBox(at: CGPoint(x: x, y: y))
        }
        
        var strongBoxes = Int.random(in: 5...7)
        let random = Int.random(in: 0...20)
        if random == 0 {
            strongBoxes += 2
        } else if random == 1 || random == 2 {
            strongBoxes += 1
        }
        for _ in 0..<strongBoxes {
            let x = Int.random(in: 30...994)
            let y = Int.random(in: 150...550)
            makeStrongBox(at: CGPoint(x: x, y: y))
        }
        
        let randomExtra = Int.random(in: 0...10)
        var maxUltraBoxes = 3
        if randomExtra == 0 || randomExtra == 1 {
            maxUltraBoxes += 1
        } else if randomExtra == 10 {
            maxUltraBoxes += 2
        }
        print(maxUltraBoxes)
        let ultraStrongBoxes = Int.random(in: 1...maxUltraBoxes)
        for _ in 0..<ultraStrongBoxes {
            let x = Int.random(in: 30...994)
            let y = Int.random(in: 150...550)
            makeUltraStrongBox(at: CGPoint(x: x, y: y))
        }
        
        let extraBallsBoxes = Int.random(in: 1...1)
        for _ in 0..<extraBallsBoxes {
            let x = Int.random(in: 30...994)
            let y = Int.random(in: 150...550)
            makeExtraBallsBox(at: CGPoint(x: x, y: y))
        }
        
        if gameState.score > gameState.highScore {
            gameState.highScore = gameState.score
        }
        
        updateScoreLabel()
        ballCount = 10
        boxCount = boxes + strongBoxes + ultraStrongBoxes + extraBallsBoxes
    }
    
    func explodeBox(_ box: SKNode, originalType: String?) {
        var explosion: SKEmitterNode?

        switch originalType {
            case "box": explosion = SKEmitterNode(fileNamed: "RedBoxExplosion")
            case "strongBox": explosion = SKEmitterNode(fileNamed: "BlueBoxExplosion")
            case "ultraStrongBox": explosion = SKEmitterNode(fileNamed: "GreenBoxExplosion")
            case "extraBallsBox": explosion = SKEmitterNode(fileNamed: "PurpleBoxExplosion")
            default: break
        }

        if let explosion = explosion {
            explosion.position = box.position
            explosion.zPosition = 50
            addChild(explosion)
            explosion.run(SKAction.sequence([.wait(forDuration: 2), .removeFromParent()]))
        }

        box.run(SKAction.sequence([
            .group([.scale(to: 0.0, duration: 0.2), .fadeOut(withDuration: 0.2)]),
            .removeFromParent()
        ]))
    }

    
    func showBallHits(_ ball: SKNode) {
        if let hits = ball.userData?["hits"] as? Int {
            let label = SKLabelNode(fontNamed: "Chalkduster")
            label.text = "Hits: \(hits)"
            label.fontSize = 20
            label.position = ball.position
            label.zPosition = 30
            addChild(label)

            let moveUp = SKAction.moveBy(x: 0, y: 30, duration: 0.8)
            let fadeOut = SKAction.fadeOut(withDuration: 0.8)
            let remove = SKAction.removeFromParent()
            label.run(SKAction.sequence([.group([moveUp, fadeOut]), remove]))
        }
    }
    
    func createSpinMeter() {
        // Bar
        spinMeterBar = SKSpriteNode(color: .darkGray, size: CGSize(width: 300, height: 8))
        spinMeterBar.position = CGPoint(x: 200, y: 730)
        spinMeterBar.alpha = 0.8
        spinMeterBar.zPosition = 10
        addChild(spinMeterBar)

        // Knob
        spinMeterKnob = SKSpriteNode(color: .white, size: CGSize(width: 20, height: 20))
        spinMeterKnob.position = spinMeterBar.position
        spinMeterKnob.zPosition = 11
        spinMeterKnob.name = "spinKnob"
        addChild(spinMeterKnob)
    }
}
