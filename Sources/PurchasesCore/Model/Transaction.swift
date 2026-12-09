import Foundation
import StoreKit

public typealias DuckTransaction = DuckPurchasesCore.Transaction

public struct Transaction {
  public enum Event {
    case purchaseNonConsumable

    case subscriptionTrialStarted
    case subscriptionTrialConverted
    case subscriptionStarted
    case subscriptionRenewed
  }

  public let product: StoreKit.Product?
  private let transaction: StoreKit.Transaction
  public let event: Event

  public init(
    product: StoreKit.Product?,
    transaction: StoreKit.Transaction,
    event: Event
  ) {
    self.product = product
    self.transaction = transaction
    self.event = event
  }

  public var id: UInt64 {
    transaction.id
  }

  /// The list price of the plan the transaction bills, or what it charged.
  /// A monthly commitment payment is priced per month: `product.price` is the upfront plan.
  public var price: Decimal? {
    #if compiler(>=6.3.2)
      if #available(iOS 26.4, macOS 26.4, *), let plan = transaction.billingPlanType, plan != .upFront {
        return product?.subscription?.pricingTerms
          .first { $0.billingPlanType == plan }?
          .billingPrice ?? transaction.price
      }
    #endif
    return product?.price ?? transaction.price
  }

  public var billingPlanType: Product.SubscriptionInfo.BillingPlanType? {
    #if compiler(>=6.3.2)
      if #available(iOS 26.4, macOS 26.4, *) {
        return transaction.billingPlanType.map { .init(rawValue: $0.rawValue) }
      }
    #endif
    return nil
  }

  /// What the user paid: 0 for a free trial, the offer price under an offer.
  /// `price` is the product's list price.
  public var paidPrice: Decimal? {
    transaction.price
  }

  public var productID: String {
    transaction.productID
  }

  public var productType: StoreKit.Product.ProductType {
    transaction.productType
  }

  public var currency: Locale.Currency? {
    transaction.currency
  }

  public var storefront: Storefront {
    transaction.storefront
  }

  public var startsFreeTrial: Bool {
    transaction.startsFreeTrial
  }
}

extension Transaction: Equatable {}
extension Transaction: Hashable {}

extension Transaction.Event: Equatable {}
extension Transaction.Event: Hashable {}
