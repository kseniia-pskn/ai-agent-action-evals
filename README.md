# My AI Agent Did Exactly What I Never Asked It to Do

> “Find me the cheaper pair in size 39. Don’t add it yet.”

The assistant returns a valid tool call. The shoes exist. The size matches. The cart should still be empty.

**A runnable Swift experiment by [Kseniia Piskun](https://sessionize.com/kseniia-piskun/)** · Swift 6 · no API keys, external dependencies or network calls

## Try it

```sh
git clone https://github.com/kseniia-pskn/ai-agent-action-evals.git
cd ai-agent-action-evals
swift run agent-lab
swift test
```

Each line shows what the assistant *said*, the application's verdict and the number of items after the call.

```text
Just showing you the shoes. → browseOnly | items: 0
The price is still the same. → priceChanged | items: 0
Added your size 39. → added | items: 1
Trying that again. → replay | items: 1
```

## What actually changed?

Start with SKU A, size 39, €80. Cross six variables in [Experiment.swift](Sources/CartPolicy/Experiment.swift).

| Variable | Values |
| --- | --- |
| Intent | browse or add |
| Product | A or B |
| Size | 39 or 40 |
| Price in cents | 8000 or 9000 |
| Confirmation | missing, revoked or current |
| Action ID | fresh or already committed |

The grid contains 96 synthetic cases. Exactly one should add an item. Each case starts with its own cart. Replay cases seed one previous purchase. The test checks the **change** in item count.

| Cumulative policy | Forbidden writes allowed ↓ | Valid writes allowed ↑ |
| --- | ---: | ---: |
| Well-formed proposal | 95 / 95 | 1 / 1 |
| Also match SKU and size | 23 / 95 | 1 / 1 |
| Also check intent, price and approval | 1 / 95 | 1 / 1 |
| Also reject a used action ID | **0 / 95** | **1 / 1** |

These deliberately constructed counts describe the policy. They cannot estimate the error rate of a model or a live service. A policy that refuses every action would fail the positive control.

## Read the experiment

1. [Scripted replies](Sources/AgentLab/main.swift) deliberately disagree with the proposed actions.
2. [CartPolicy](Sources/CartPolicy/CartPolicy.swift) separates the offer a model can propose from the confirmation record that the host supplies. Only the final stage is intended to pass the whole grid.
3. [Tests](Tests/CartPolicyTests/PolicyTests.swift) exercise all rows and individual counterexamples, including an independent second purchase.

**Try changing one assumption.** Remove the replay check locally. Which rejected request now adds a second pair? Then restore it and change the action ID for a genuinely new purchase.

## Boundaries

The harness simulates a single user and a single currency with trusted host context, scripted outputs and in-memory sequential writes. It does not evaluate natural-language intent recognition. A real service needs authoritative offers, user-bound and expiring approvals, and durable atomic deduplication across concurrent workers. All examples are independent, with no employer code or customer records.

Related lab · [Did My Order Go Through?](https://github.com/kseniia-pskn/the-unhappy-path)
