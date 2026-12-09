import DuckPurchasesClient
import Foundation
import Testing

@testable import DuckPurchasesAdaptyClient

struct PaywallBillingPlanTests {
  @Test func `a paywall keeps upfront and monthly rows of one product`() {
    let products = [product(.upFront), product(.monthly)]

    #expect(products.uniquingBillingPlans() == products)
  }

  @Test func `a monthly row that fell back to upfront is hidden`() {
    let products = [product(.upFront), product(.upFront)]

    #expect(products.uniquingBillingPlans() == [product(.upFront)])
  }
}

private extension PaywallBillingPlanTests {
  func product(_ plan: Product.SubscriptionInfo.BillingPlanType) -> Product {
    let year = Product.SubscriptionPeriod(unit: .year, value: 1)
    let isMonthly = plan == .monthly
    return Product(
      id: "yearly",
      displayName: "Yearly",
      description: "Yearly subscription",
      price: 60,
      priceLocale: Locale(identifier: "en_US"),
      displayPrice: "$60",
      subscription: .init(
        introductoryOffer: nil,
        promotionalOffers: [],
        winBackOffers: [],
        subscriptionGroupID: "premium",
        subscriptionPeriod: year,
        isEligibleForIntroOffer: false,
        pricingTerms: .init(
          billingPlanType: plan,
          billingPrice: isMonthly ? 5 : 60,
          billingDisplayPrice: isMonthly ? "$5" : "$60",
          billingPeriod: isMonthly ? .init(unit: .month, value: 1) : year,
          commitmentInfo: .init(price: 60, displayPrice: "$60", period: year)
        )
      )
    )
  }
}
