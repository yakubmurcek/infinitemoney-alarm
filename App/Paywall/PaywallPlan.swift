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

    /// The line next to the button: what is charged, when, and that it renews.
    var termsLine: String {
        if let trialDays {
            return "\(trialDays) days free, then \(price)/\(unit). Renews automatically until you cancel in Settings, at least 24 hours before the trial ends."
        }
        return "\(price)/\(unit). Renews automatically until you cancel in Settings, at least 24 hours before the period ends."
    }

    #if DEBUG
    static let standIn: [PaywallPlan] = [
        PaywallPlan(
            id: Store.ProductID.annual, title: "Yearly", price: "$29.99", unit: "year",
            detail: "3 days free, then $2.49/month", badge: "SAVE 74%", trialDays: 3
        ),
        PaywallPlan(
            id: Store.ProductID.monthly, title: "Monthly", price: "$9.99", unit: "month",
            detail: "Billed monthly, no trial", badge: nil, trialDays: nil
        ),
    ]
    #endif
}
