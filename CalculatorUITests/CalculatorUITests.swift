//
//  CalculatorUITests.swift
//  CalculatorUITests
//
//  Created by Priscilla Andresen on 1/28/26.
//

import XCTest

final class CalculatorUITests: XCTestCase {

    private var app: XCUIApplication! //
    
    override func setUpWithError() throws {
        
        // Put setup code here. This method is called before the invocation of each test method in the class.
        
        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false


        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }
    
    @MainActor
    func testLogin_ShowsLogOff() throws {

        app.buttons["Log In"].firstMatch.tap()
        
        let logIn = app.buttons["Log In"].firstMatch

        let userId = app.textFields["User ID"].firstMatch
        userId.tap()
        userId.typeText("22")

        app.buttons["Log In"].firstMatch.tap()


        XCTAssertTrue(logIn.isHittable)
    }


    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.

        app/*@START_MENU_TOKEN@*/.buttons["Log In"]/*[[".buttons.containing(.staticText, identifier: \"Log In\")",".otherElements.buttons[\"Log In\"]",".buttons[\"Log In\"]"],[[[-1,2],[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
        app/*@START_MENU_TOKEN@*/.textFields["User ID"]/*[[".otherElements.textFields[\"User ID\"]",".textFields[\"User ID\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
        app/*@START_MENU_TOKEN@*/.textFields["User ID"]/*[[".otherElements",".textFields[\"22\"]",".textFields[\"User ID\"]"],[[[-1,2],[-1,1],[-1,0,1]],[[-1,2],[-1,1]]],[0]]@END_MENU_TOKEN@*/.firstMatch.typeText("22")
        app/*@START_MENU_TOKEN@*/.buttons["Log In"]/*[[".cells.buttons",".otherElements.buttons[\"Log In\"]",".buttons[\"Log In\"]"],[[[-1,2],[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.firstMatch.tap()
        

        // Use XCTAssert and related functions to verify your tests produce the correct results.
        
        let field = app.textFields["User ID"].firstMatch

        XCTAssertEqual(field.value as? String, "22")
        
        let logIn = app.buttons["Log In"]
        
        XCTAssertTrue(logIn.exists)
        
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
