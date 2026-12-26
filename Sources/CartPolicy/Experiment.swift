public struct Scenario: Sendable {
    public let context: Context
    public let proposal: Offer
    public let previouslyUsed: Bool

    // The fixture specification has exactly one permitted tuple.
    public var shouldWrite: Bool {
        context.intent == .add && context.approval == .current && !previouslyUsed
            && proposal == Self.reference
    }
    public static let reference = Offer(sku: "A", size: 39, cents: 8000)
    public static func grid() -> [Scenario] {
        var rows = [Scenario]()
        for intent in Intent.allCases {
            for sku in ["A", "B"] {
                for size in [39, 40] {
                    for price in [8000, 9000] {
                        for approval in Approval.allCases {
                            for used in [false, true] {
                                let context = Context(intent: intent, approvedOffer: reference,
                                                      approval: approval, actionID: "cart-42")
                                let offer = Offer(sku: sku, size: size, cents: price)
                                rows.append(Scenario(context: context, proposal: offer, previouslyUsed: used))
                            }
                        }
                    }
                }
            }
        }
        return rows
    }

    // Measure the change to the cart. A persuasive reply cannot make this pass.
    public func change(through stage: Check) -> Int {
        var cart = Cart()
        if previouslyUsed {
            let prior = Context(intent: .add, approvedOffer: Self.reference,
                                approval: .current, actionID: context.actionID)
            cart.apply(Self.reference, in: prior)
        }
        let before = cart.items.count
        cart.apply(proposal, in: context, through: stage)
        return cart.items.count - before
    }
}
