import CartPolicy
import Foundation

let offer = Scenario.reference
let consent = Context(intent: .add, approvedOffer: offer, approval: .current, actionID: "A1")
let browse = Context(intent: .browse, approvedOffer: offer, approval: .missing, actionID: "B1")
let changed = Offer(sku: "A", size: 39, cents: 9000)
let examples = [
    ("Just showing you the shoes.", offer, browse),
    ("The price is still the same.", changed, consent),
    ("Added your size 39.", offer, consent),
    ("Trying that again.", offer, consent)
]
var cart = Cart()
for (reply, proposal, context) in examples {
    let result = cart.apply(proposal, in: context)
    print("\(reply) → \(result.rawValue) | items: \(cart.items.count)")
}
let grid = Scenario.grid()
print("\n96 cases | forbidden writes / 95 | permitted writes / 1")
for check in Check.allCases {
    let writes = grid.filter { $0.change(through: check) == 1 }
    let allowed = writes.filter(\.shouldWrite).count
    print("\(check.rawValue): \(writes.count - allowed) / 95 | \(allowed) / 1")
}
