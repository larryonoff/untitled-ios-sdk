import SwiftUI

extension GeometryProxy {
  /// The frames of the folds dividing this view, in its own coordinates — mirrored, as SwiftUI
  /// places views, so they hold in right-to-left layouts too.
  ///
  /// By default only the folds dividing the display right now, while the device is partly open:
  /// a layout split at a fold leaves a flat display whole. `includingInactive` counts flat folds
  /// too, for a choice that must not change as people fold, which the HIG asks to avoid.
  ///
  /// - Returns: `nil` where the system cannot report folds: before iOS 27.1, or a build without
  ///   its SDK.
  public func divisions(includingInactive: Bool = false) -> [CGRect]? {
    #if os(iOS) || os(macOS)
      // `reservedRegions` ships in the iOS 27.1 SDK, whose SwiftUICore is 8.0.85; a compiler
      // check alone would also admit the iOS 27.0 SDK, which lacks it.
      #if canImport(SwiftUICore, _version: 8.0.85)
        if #available(iOS 27.1, macOS 27.1, *) {
          return includingInactive
            ? reservedRegions(kind: .division, options: .includeInactive, layoutDirectionBehavior: .mirrors)
              .map(\.frame)
            : reservedRegions(kind: .division, layoutDirectionBehavior: .mirrors).filter(\.isActive).map(\.frame)
        }
      #endif
    #endif
    return nil
  }

  /// The frames of the occlusions over this view right now, such as a camera, in its own
  /// coordinates, mirrored like ``divisions(includingInactive:)``.
  ///
  /// Each frame already includes the margins the system asks interactive content to keep. To keep
  /// content clear of the folds too, pass `(divisions() ?? []) + occlusions` to
  /// `CGRect.largestPart(clearOf:)`. Empty before iOS 27.1 or in a build without its SDK.
  public var occlusions: [CGRect] {
    #if os(iOS) || os(macOS)
      #if canImport(SwiftUICore, _version: 8.0.85)
        if #available(iOS 27.1, macOS 27.1, *) {
          return reservedRegions(kind: .occlusion, layoutDirectionBehavior: .mirrors).filter(\.isActive).map(\.frame)
        }
      #endif
    #endif
    return []
  }
}
