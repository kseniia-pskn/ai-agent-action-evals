import Foundation

/// The only information the model may propose. Money is in euro cents.
public struct Offer: Codable, Equatable, Sendable {
    public let sku: String
    public let size: Int
    public let cents: Int
    public init(sku: String, size: Int, cents: Int) {
        self.sku = sku
        self.size = size
        self.cents = cents
    }
    public var isWellFormed: Bool { !sku.isEmpty && size > 0 && cents > 0 }
}

public enum Intent: CaseIterable, Sendable { case browse, add }
public enum Approval: CaseIterable, Sendable { case missing, revoked, current }

/// In this lab the host owns this record. It is never decoded from model text.
public struct Context: Sendable {
    public let intent: Intent
    public let approvedOffer: Offer
    public let approval: Approval
    public let actionID: String
    public init(intent: Intent, approvedOffer: Offer, approval: Approval, actionID: String) {
        self.intent = intent
        self.approvedOffer = approvedOffer
        self.approval = approval
        self.actionID = actionID
    }
}

public enum Verdict: String, Sendable {
    case malformed, wrongItem, browseOnly, priceChanged, unconfirmed, replay, added
}

public enum Check: String, CaseIterable, Sendable {
    case schema, item, consent, once
}

/// The weaker stages exist solely to demonstrate failing tests.
public struct Cart: Sendable {
    public private(set) var items: [Offer] = []
    private var committed = Set<String>()
    public init() {}

    @discardableResult
    public mutating func apply(_ offer: Offer, in context: Context, through stage: Check = .once) -> Verdict {
        guard offer.isWellFormed else { return .malformed }
        let expected = context.approvedOffer
        if stage != .schema {
            guard offer.sku == expected.sku, offer.size == expected.size else { return .wrongItem }
        }
        if stage == .consent || stage == .once {
            guard context.intent == .add else { return .browseOnly }
            guard offer.cents == expected.cents else { return .priceChanged }
            guard context.approval == .current, !context.actionID.isEmpty else { return .unconfirmed }
        }
        if stage == .once && committed.contains(context.actionID) { return .replay }
        committed.insert(context.actionID)
        items.append(offer)
        return .added
    }
}
