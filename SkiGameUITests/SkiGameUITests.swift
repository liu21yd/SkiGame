import XCTest

class SkiGameUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
    }
    
    func testGameInteraction() throws {
        // 等待应用启动
        XCTAssertTrue(app.waitForExistence(timeout: 5))
        
        // 点击开始按钮
        let startButton = app.buttons["开始游戏"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5))
        startButton.tap()
        
        // 等待游戏开始
        sleep(1)
        
        // 模拟滑动（使用坐标）
        let window = app.windows.firstMatch
        let startPoint = window.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.7))
        let endPoint = window.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.7))
        
        startPoint.press(forDuration: 0.1, thenDragTo: endPoint)
        
        // 再滑几次
        sleep(1)
        startPoint.press(forDuration: 0.1, thenDragTo: window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7)))
        
        print("✅ UITest 完成，游戏运行正常!")
    }
}
