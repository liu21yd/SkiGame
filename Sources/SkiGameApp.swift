import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = UINavigationController(rootViewController: GameViewController())
        window?.makeKeyAndVisible()
        return true
    }
}

class CoinView: UIImageView {
    let isObstacle: Bool
    
    init(isObstacle: Bool) {
        self.isObstacle = isObstacle
        super.init(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        self.image = UIImage(systemName: isObstacle ? "💣" : "🪙")
        self.tintColor = isObstacle ? .systemRed : .systemYellow
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class GameViewController: UIViewController {
    var playerImage: UIImageView!
    var scoreLabel: UILabel!
    var speedLabel: UILabel!
    var startButton: UIButton!
    var restartButton: UIButton!
    var finalScoreLabel: UILabel!
    var gameAreaView: UIView!
    
    var playerX: CGFloat = 0.5
    var coins: [CoinView] = []
    var score: Int = 0
    var gameOver: Bool = false
    var gameStarted: Bool = false
    var gameSpeed: CGFloat = 0.006  // 稍微快一点
    var timer: Timer?
    
    var screenWidth: CGFloat = 0
    var screenHeight: CGFloat = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        
        screenWidth = view.bounds.width
        screenHeight = view.bounds.height
        
        setupUI()
        
        // 调试：自动开始游戏（不依赖按钮）
        print("🌀 [DEBUG] viewDidLoad - 自动开始游戏")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.startGame()
        }
    }
    
    func setupUI() {
        // 分数标签
        scoreLabel = UILabel()
        scoreLabel.text = "🏆 分数: 0"
        scoreLabel.font = .systemFont(ofSize: 24, weight: .bold)
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scoreLabel)
        
        // 速度标签
        speedLabel = UILabel()
        speedLabel.text = "⚡ 速度: \(Int(gameSpeed * 1000))"
        speedLabel.font = .systemFont(ofSize: 24, weight: .bold)
        speedLabel.textColor = .systemOrange
        speedLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(speedLabel)
        
        // 游戏区域
        gameAreaView = UIView()
        gameAreaView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gameAreaView)
        
        // 玩家
        playerImage = UIImageView(image: UIImage(systemName: "figure.skiing.downhill"))
        playerImage.tintColor = .label
        playerImage.translatesAutoresizingMaskIntoConstraints = false
        gameAreaView.addSubview(playerImage)
        
        // 开始按钮
        startButton = UIButton(type: .system)
        startButton.setTitle("🎿 开始游戏", for: .normal)
        startButton.titleLabel?.font = .systemFont(ofSize: 28, weight: .bold)
        startButton.backgroundColor = .systemGreen
        startButton.setTitleColor(.white, for: .normal)
        startButton.layer.cornerRadius = 25
        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.addTarget(self, action: #selector(startGame), for: .touchUpInside)
        view.addSubview(startButton)
        
        // 重新开始按钮
        restartButton = UIButton(type: .system)
        restartButton.setTitle("🔄 再玩一次", for: .normal)
        restartButton.titleLabel?.font = .systemFont(ofSize: 24, weight: .bold)
        restartButton.backgroundColor = .systemBlue
        restartButton.setTitleColor(.white, for: .normal)
        restartButton.layer.cornerRadius = 25
        restartButton.translatesAutoresizingMaskIntoConstraints = false
        restartButton.addTarget(self, action: #selector(startGame), for: .touchUpInside)
        restartButton.isHidden = true
        view.addSubview(restartButton)
        
        // 最终分数
        finalScoreLabel = UILabel()
        finalScoreLabel.text = "💥 游戏结束!\n🏆 最终得分: 0"
        finalScoreLabel.textAlignment = .center
        finalScoreLabel.font = .systemFont(ofSize: 32, weight: .bold)
        finalScoreLabel.textColor = .systemRed
        finalScoreLabel.numberOfLines = 0
        finalScoreLabel.translatesAutoresizingMaskIntoConstraints = false
        finalScoreLabel.isHidden = true
        view.addSubview(finalScoreLabel)
        
        // 布局
        NSLayoutConstraint.activate([
            scoreLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            scoreLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            
            speedLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            speedLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            gameAreaView.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 20),
            gameAreaView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gameAreaView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gameAreaView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            playerImage.centerXAnchor.constraint(equalTo: gameAreaView.centerXAnchor),
            playerImage.bottomAnchor.constraint(equalTo: gameAreaView.bottomAnchor, constant: -100),
            playerImage.widthAnchor.constraint(equalToConstant: 50),
            playerImage.heightAnchor.constraint(equalToConstant: 50),
            
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            startButton.widthAnchor.constraint(equalToConstant: 220),
            startButton.heightAnchor.constraint(equalToConstant: 60),
            
            restartButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            restartButton.topAnchor.constraint(equalTo: finalScoreLabel.bottomAnchor, constant: 20),
            restartButton.widthAnchor.constraint(equalToConstant: 200),
            restartButton.heightAnchor.constraint(equalToConstant: 60),
            
            finalScoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            finalScoreLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50)
        ])
        
        // 添加手势
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        view.addGestureRecognizer(panGesture)
    }
    
    @objc func startGame() {
        print("🎮 [DEBUG] startGame() 被调用")
        print("   gameStarted: \(gameStarted)")
        
        gameStarted = true
        gameOver = false
        score = 0
        gameSpeed = 0.006
        coins.forEach { $0.removeFromSuperview() }
        coins.removeAll()
        
        scoreLabel.text = "🏆 分数: \(score)"
        speedLabel.text = "⚡ 速度: \(Int(gameSpeed * 1000))"
        
        startButton.isHidden = true
        finalScoreLabel.isHidden = true
        restartButton.isHidden = true
        
        updatePlayerPosition()
        
        // 启动计时器
        timer?.invalidate()
        timer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(updateGame), userInfo: nil, repeats: true)
        
        print("✅ [DEBUG] Timer 已启动")
        print("   coins 数量: \(coins.count)")
    }
    
    @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard gameStarted && !gameOver else { return }
        
        let location = gesture.location(in: gameAreaView)
        playerX = max(0.1, min(0.9, location.x / screenWidth))
        updatePlayerPosition()
    }
    
    func updatePlayerPosition() {
        playerImage.center = CGPoint(x: playerX * screenWidth, y: screenHeight - 170)
    }
    
    @objc func updateGame() {
        guard gameStarted && !gameOver else { return }
        
        // 生成金币/炸弹
        if Int.random(in: 1...60) <= 2 {
            let isObstacle = score > 30 && Bool.random()  // 降低阈值
            let coin = CoinView(isObstacle: isObstacle)
            
            let randomX = CGFloat.random(in: 40...screenWidth - 40)
            coin.center = CGPoint(x: randomX, y: -40)
            
            gameAreaView.addSubview(coin)
            coins.append(coin)
            
            print("🪙 [DEBUG] 生成新物品, coins.count = \(coins.count), isObstacle = \(isObstacle)")
        }
        
        // 移动所有物品
        var removeIndices: [Int] = []
        
        for i in 0..<coins.count {
            let coin = coins[i]
            coin.center.y += gameSpeed * screenHeight * 25
            
            // 碰撞检测
            let playerY = screenHeight - 170
            let playerLeft = playerX * screenWidth - 25
            let playerRight = playerX * screenWidth + 25
            
            if coin.center.y >= playerY - 25 && coin.center.y <= playerY + 25 &&
               coin.center.x >= playerLeft && coin.center.x <= playerRight {
                
                if coin.isObstacle {
                    gameOver = true
                    timer?.invalidate()
                    
                    finalScoreLabel.text = "💥 游戏结束!\n🏆 最终得分: \(score)"
                    finalScoreLabel.isHidden = false
                    restartButton.isHidden = false
                    print("💥 [DEBUG] 撞到炸弹，游戏结束")
                    return
                } else {
                    score += 10
                    scoreLabel.text = "🏆 分数: \(score)"
                    coin.removeFromSuperview()
                    removeIndices.append(i)
                    print("💰 [DEBUG] 接到金币, score = \(score)")
                    continue
                }
            }
            
            // 移出屏幕
            if coin.center.y > screenHeight {
                score += 5
                scoreLabel.text = "🏆 分数: \(score)"
                coin.removeFromSuperview()
                removeIndices.append(i)
            }
        }
        
        // 移除已处理的硬币
        for index in removeIndices.sorted(by: >) {
            if index < coins.count {
                coins.remove(at: index)
            }
        }
        
        // 增加难度
        if score > 0 && score % 50 == 0 {
            gameSpeed = min(gameSpeed + 0.001, 0.015)
            speedLabel.text = "⚡ 速度: \(Int(gameSpeed * 1000))"
            print("⚡ [DEBUG] 速度增加: \(gameSpeed)")
        }
    }
}
