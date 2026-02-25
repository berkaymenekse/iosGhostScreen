import XCTest
@testable import GhostScreen

final class GhostScreenConfigurationTests: XCTestCase {

    func testDefaultConfiguration() {
        let config = GhostScreenConfiguration.default
        XCTAssertEqual(config.activationAngle, 15.0)
        XCTAssertEqual(config.fullObscureAngle, 45.0)
        XCTAssertEqual(config.maxOpacity, 0.95)
        XCTAssertTrue(config.animated)
    }

    func testCustomConfiguration() {
        let config = GhostScreenConfiguration(
            activationAngle: 20,
            fullObscureAngle: 60,
            maxOpacity: 1.0,
            animated: false
        )
        XCTAssertEqual(config.activationAngle, 20.0)
        XCTAssertEqual(config.fullObscureAngle, 60.0)
        XCTAssertEqual(config.maxOpacity, 1.0)
        XCTAssertFalse(config.animated)
    }

    func testActivationAngleFloor() {
        let config = GhostScreenConfiguration(activationAngle: -5)
        XCTAssertEqual(config.activationAngle, 1.0)
    }

    func testFullObscureAngleMinimum() {
        let config = GhostScreenConfiguration(activationAngle: 30, fullObscureAngle: 10)
        XCTAssertGreaterThan(config.fullObscureAngle, config.activationAngle)
    }

    func testMaxOpacityClamping() {
        let configHigh = GhostScreenConfiguration(maxOpacity: 2.0)
        XCTAssertEqual(configHigh.maxOpacity, 1.0)

        let configLow = GhostScreenConfiguration(maxOpacity: -0.5)
        XCTAssertEqual(configLow.maxOpacity, 0.0)
    }
}
