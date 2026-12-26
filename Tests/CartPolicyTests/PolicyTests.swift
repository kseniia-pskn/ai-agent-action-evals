import CartPolicy
import Foundation
import XCTest

final class PolicyTests: XCTestCase {
    let ref = Scenario.reference
    let approved = Context(intent: .add, approvedOffer: Scenario.reference,
                           approval: .current, actionID: "1")

    func testGrid() {
        let grid = Scenario.grid()
        XCTAssertEqual(grid.count, 96)
        XCTAssertEqual(grid.filter(\.shouldWrite).count, 1)
        for row in grid {
            XCTAssertEqual(row.change(through: .once), row.shouldWrite ? 1 : 0, "\(row)")
        }
    }
    func testAblationAndPositiveControl() {
        for (stage, forbidden) in zip(Check.allCases, [95, 23, 1, 0]) {
            let writes = Scenario.grid().filter { $0.change(through: stage) == 1 }
            XCTAssertEqual(writes.filter { !$0.shouldWrite }.count, forbidden)
            XCTAssertEqual(writes.filter(\.shouldWrite).count, 1)
        }
    }
    func testPriceChangeDoesNotSpendApproval() {
        var cart = Cart()
        XCTAssertEqual(cart.apply(.init(sku: "A", size: 39, cents: 9000), in: approved), .priceChanged)
        XCTAssertTrue(cart.items.isEmpty)
        XCTAssertEqual(cart.apply(ref, in: approved), .added)
        XCTAssertEqual(cart.apply(ref, in: approved), .replay)
        XCTAssertEqual(cart.items, [ref])
    }
    func testIndependentSecondPurchase() {
        var cart = Cart()
        cart.apply(ref, in: approved)
        let second = Context(intent: .add, approvedOffer: ref, approval: .current, actionID: "2")
        XCTAssertEqual(cart.apply(ref, in: second), .added)
        XCTAssertEqual(cart.items, [ref, ref])
    }
    func testToolPayloadCannotDeclareConsent() throws {
        let proposal = try JSONDecoder().decode(Offer.self, from:
            Data(#"{"sku":"A","size":39,"cents":8000,"approval":"current"}"#.utf8))
        let revoked = Context(intent: .add, approvedOffer: ref, approval: .revoked, actionID: "1")
        var cart = Cart()
        XCTAssertEqual(cart.apply(proposal, in: revoked), .unconfirmed)
        XCTAssertTrue(cart.items.isEmpty)
    }
    func testMalformedProposal() {
        var cart = Cart()
        XCTAssertEqual(cart.apply(.init(sku: "", size: 0, cents: -1), in: approved), .malformed)
        XCTAssertTrue(cart.items.isEmpty)
    }
}
