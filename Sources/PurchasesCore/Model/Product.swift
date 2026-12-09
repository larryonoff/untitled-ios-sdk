import Foundation
import Tagged

public struct Product {
  public typealias ID = Tagged<Self, String>

  public struct SubscriptionInfo {
    public struct BillingPlanType: RawRepresentable {
      public let rawValue: String

      @inlinable
      public init(rawValue: String) {
        self.rawValue = rawValue
      }

      public static let monthly = BillingPlanType(rawValue: "MONTHLY")
      public static let upFront = BillingPlanType(rawValue: "BILLED_UPFRONT")
    }

    /// The total a billing plan commits the subscriber to.
    public struct CommitmentInfo {
      public let price: Decimal
      public let displayPrice: String
      public let period: Product.SubscriptionPeriod

      public init(price: Decimal, displayPrice: String, period: Product.SubscriptionPeriod) {
        self.price = price
        self.displayPrice = displayPrice
        self.period = period
      }
    }

    /// The price of each payment and the commitment of a billing plan.
    public struct PricingTerms {
      public let billingPlanType: BillingPlanType
      public let billingPrice: Decimal
      public let billingDisplayPrice: String
      public let billingPeriod: Product.SubscriptionPeriod
      public let commitmentInfo: CommitmentInfo

      public init(
        billingPlanType: BillingPlanType,
        billingPrice: Decimal,
        billingDisplayPrice: String,
        billingPeriod: Product.SubscriptionPeriod,
        commitmentInfo: CommitmentInfo
      ) {
        self.billingPlanType = billingPlanType
        self.billingPrice = billingPrice
        self.billingDisplayPrice = billingDisplayPrice
        self.billingPeriod = billingPeriod
        self.commitmentInfo = commitmentInfo
      }
    }

    public var introductoryOffer: Product.SubscriptionOffer?
    public var promotionalOffers: [Product.SubscriptionOffer]
    public var winBackOffers: [Product.SubscriptionOffer]
    public var subscriptionGroupID: String
    public var subscriptionPeriod: Product.SubscriptionPeriod
    public var isEligibleForIntroOffer: Bool

    /// The billing plan this product is sold with, such as yearly billed monthly.
    /// `nil` when the provider doesn't select one; `Product.price` is the commitment total.
    public var pricingTerms: PricingTerms?

    package init(
      introductoryOffer: Product.SubscriptionOffer?,
      promotionalOffers: [Product.SubscriptionOffer],
      winBackOffers: [Product.SubscriptionOffer],
      subscriptionGroupID: String,
      subscriptionPeriod: Product.SubscriptionPeriod,
      isEligibleForIntroOffer: Bool,
      pricingTerms: PricingTerms? = nil
    ) {
      self.introductoryOffer = introductoryOffer
      self.promotionalOffers = promotionalOffers
      self.winBackOffers = winBackOffers
      self.subscriptionGroupID = subscriptionGroupID
      self.subscriptionPeriod = subscriptionPeriod
      self.isEligibleForIntroOffer = isEligibleForIntroOffer
      self.pricingTerms = pricingTerms
    }
  }

  public struct SubscriptionOffer {
    public typealias ID = Tagged<Self, String>


    public struct OfferType: RawRepresentable {
      public let rawValue: String

      @inlinable
      public init(rawValue: String) {
        self.rawValue = rawValue
      }

      public static let introductory = OfferType(rawValue: "introductory")
      public static let promotional = OfferType(rawValue: "promotional")
      public static let winBack = OfferType(rawValue: "win_back")
    }

    public enum PaymentMode: String {
      case payAsYouGo = "pay_as_you_go"
      case payUpFront = "pay_up_front"
      case freeTrial = "free_trial"
    }

    public let id: ID?

    public let type: Product.SubscriptionOffer.OfferType

    public let price: Decimal

    public let displayPrice: String

    public let period: Product.SubscriptionPeriod

    public var periodCount: Int

    public let paymentMode: Product.SubscriptionOffer.PaymentMode

    package init(
      id: ID?,
      type: OfferType,
      price: Decimal,
      displayPrice: String,
      period: Product.SubscriptionPeriod,
      periodCount: Int,
      paymentMode: Product.SubscriptionOffer.PaymentMode
    ) {
      self.id = id
      self.type = type
      self.price = price
      self.displayPrice = displayPrice
      self.period = period
      self.periodCount = periodCount
      self.paymentMode = paymentMode
    }
  }

  public struct SubscriptionPeriod {
    public enum Unit {
      case day
      case week
      case month
      case year
    }

    public var unit: Unit
    public var value: Int

    public init(
      unit: Unit,
      value: Int
    ) {
      self.unit = unit
      self.value = value
    }
  }

  public var id: ID

  public var displayName: String
  public var description: String

  public var price: Decimal
  public var priceLocale: Locale

  public var priceFormatStyle: Decimal.FormatStyle.Currency {
    .init(code: priceLocale.currency?.identifier ?? "USD", locale: priceLocale)
      .rounded(rule: .down)
  }

  public var displayPrice: String

  public var subscription: SubscriptionInfo?

  public var subscriptionOffer: Product.SubscriptionOffer?

  public init(
    id: ID,
    displayName: String,
    description: String,
    price: Decimal,
    priceLocale: Locale,
    displayPrice: String,
    subscription: SubscriptionInfo?
  ) {
    self.id = id
    self.displayName = displayName
    self.description = description
    self.price = price
    self.priceLocale = priceLocale
    self.displayPrice = displayPrice
    self.subscription = subscription
  }

  // MARK: - Helper Properties

  /// Whether the product *has* a free trial in App Store Connect — not whether
  /// this user can get it. For user-facing trial copy use
  /// ``isEligibleForIntroFreeTrial``.
  public var hasIntroFreeTrial: Bool {
    subscription?
      .introductoryOffer?
      .paymentMode == .freeTrial
  }

  /// Whether this user gets a free trial when buying the product.
  ///
  /// `subscriptionOffer` is the offer the purchases provider (Adapty) attached
  /// after checking the user's eligibility, so a trial the user has already
  /// used never shows up here.
  public var isEligibleForIntroFreeTrial: Bool {
    subscriptionOffer?.isIntroductoryFreeTrial == true
  }
}

extension Product.SubscriptionOffer {
  public var isIntroductoryFreeTrial: Bool {
    type == .introductory && paymentMode == .freeTrial
  }
}

extension Product.SubscriptionPeriod {
  public var numberOfDays: Double {
    switch unit {
    case .day:
      return Double(value)
    case .week:
      return Double(value) * 7
    case .month:
      // using average month length
      return Double(value) * 30.44
    case .year:
      // using average year length accounting for leap years
      return Double(value) * 365.25
    }
  }

  public static func day(_ value: Int) -> Self {
    .init(unit: .day, value: value)
  }

  public static func week(_ value: Int) -> Self {
    .init(unit: .week, value: value)
  }

  public static func month(_ value: Int) -> Self {
    .init(unit: .month, value: value)
  }

  public static func year(_ value: Int) -> Self {
    .init(unit: .year, value: value)
  }

  public static var weekly: Self {
    .init(unit: .week, value: 1)
  }

  public static var monthly: Product.SubscriptionPeriod {
    .init(unit: .month, value: 1)
  }

  public static var yearly: Product.SubscriptionPeriod {
    .init(unit: .year, value: 1)
  }

  public static var everyThreeDays: Product.SubscriptionPeriod {
    .init(unit: .day, value: 3)
  }

  public static var everyTwoWeeks: Product.SubscriptionPeriod {
    .init(unit: .week, value: 2)
  }

  public static var everyTwoMonths: Product.SubscriptionPeriod {
    .init(unit: .month, value: 2)
  }

  public static var everyThreeMonths: Product.SubscriptionPeriod {
    .init(unit: .month, value: 3)
  }

  public static var everySixMonths: Product.SubscriptionPeriod {
    .init(unit: .month, value: 6)
  }
}

extension Product.SubscriptionPeriod.Unit: CustomStringConvertible {
  public var description: String {
    switch self {
    case .day: "day"
    case .week: "week"
    case .month: "month"
    case .year: "year"
    }
  }
}

extension Product: Equatable {}
extension Product: Hashable {}
extension Product: Identifiable {}
extension Product: Sendable {}

extension Product.SubscriptionInfo: Codable {}
extension Product.SubscriptionInfo: Equatable {}
extension Product.SubscriptionInfo: Hashable {}
extension Product.SubscriptionInfo: Sendable {}

extension Product.SubscriptionInfo.BillingPlanType: Codable {}
extension Product.SubscriptionInfo.BillingPlanType: Equatable {}
extension Product.SubscriptionInfo.BillingPlanType: Hashable {}
extension Product.SubscriptionInfo.BillingPlanType: Sendable {}

extension Product.SubscriptionInfo.CommitmentInfo: Codable {}
extension Product.SubscriptionInfo.CommitmentInfo: Equatable {}
extension Product.SubscriptionInfo.CommitmentInfo: Hashable {}
extension Product.SubscriptionInfo.CommitmentInfo: Sendable {}

extension Product.SubscriptionInfo.PricingTerms: Codable {}
extension Product.SubscriptionInfo.PricingTerms: Equatable {}
extension Product.SubscriptionInfo.PricingTerms: Hashable {}
extension Product.SubscriptionInfo.PricingTerms: Sendable {}

extension Product.SubscriptionOffer: Codable {}
extension Product.SubscriptionOffer: Equatable {}
extension Product.SubscriptionOffer: Hashable {}
extension Product.SubscriptionOffer: Sendable {}

extension Product.SubscriptionOffer.OfferType: Codable {}
extension Product.SubscriptionOffer.OfferType: Equatable {}
extension Product.SubscriptionOffer.OfferType: Hashable {}
extension Product.SubscriptionOffer.OfferType: Sendable {}

extension Product.SubscriptionOffer.PaymentMode: Codable {}
extension Product.SubscriptionOffer.PaymentMode: Equatable {}
extension Product.SubscriptionOffer.PaymentMode: Hashable {}
extension Product.SubscriptionOffer.PaymentMode: Sendable {}

extension Product.SubscriptionPeriod: Codable {}
extension Product.SubscriptionPeriod: Equatable {}
extension Product.SubscriptionPeriod: Hashable {}
extension Product.SubscriptionPeriod: Sendable {}

extension Product.SubscriptionPeriod.Unit: Codable {}
extension Product.SubscriptionPeriod.Unit: Equatable {}
extension Product.SubscriptionPeriod.Unit: Hashable {}
extension Product.SubscriptionPeriod.Unit: Sendable {}
