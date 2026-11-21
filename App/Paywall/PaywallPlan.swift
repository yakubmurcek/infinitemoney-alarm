import Foundation

/// One plan as the paywall shows it.
struct PaywallPlan: Identifiable, Equatable {
    let id: String
    /// "Yearly", "Monthly".
    let title: String
    /// Localized billed price, "$29.99".
    let price: String
    /// "year", "month".
    let unit: String
    /// The small line under the title.
    let detail: String
    let badge: String?
    /// Free trial length for this person, nil when there is none.
    let trialDays: Int?

    /// The line right above the button: what is charged and when.
    var termsLine: String {
        if let trialDays {
            return "\(trialDays) days free, then \(price)/\(unit). Cancel anytime."
        }
        return "\(price)/\(unit). Cancel anytime."
    }

    /// Under the button: that it renews and how to stop it (3.1.2).
    var renewalLine: String {
        let end = trialDays == nil ? "the period ends" : "the trial ends"
        return "Renews automatically unless you cancel in Settings at least 24 hours before \(end)."
    }

    #if DEBUG
    static let standIn: [PaywallPlan] = [
        PaywallPlan(
            id: Store.ProductID.annual, title: "Yearly", price: "$29.99", unit: "year",
            detail: "3 days free, then $29.99/year ($2.49/mo)", badge: "SAVE 75%", trialDays: 3
        ),
        PaywallPlan(
            id: Store.ProductID.monthly, title: "Monthly", price: "$9.99", unit: "month",
            detail: "Billed monthly, no trial", badge: nil, trialDays: nil
        ),
    ]
    #endif
}
