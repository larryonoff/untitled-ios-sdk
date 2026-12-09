import CoreGraphics

extension CGRect {
  /// The first of `divisions` that splits this rectangle into a leading and a trailing part,
  /// clipped to it: a band taller than wide, spanning its height, inside its sides. A hinge may be
  /// a line with no thickness.
  public func bookFold(among divisions: [CGRect]) -> CGRect? {
    divisions
      .map { $0.intersection(self) }
      .first { division in
        !division.isNull
          && division.height > division.width
          && division.minY <= minY && division.maxY >= maxY
          && division.minX > minX && division.maxX < maxX
      }
  }

  /// The largest part of this rectangle clear of `reservations`, such as
  /// `GeometryProxy.divisions()` and `occlusions`; on a tie the topmost, then the leading one.
  ///
  /// A hinge reported as a line with no thickness still splits the rectangle. A reservation that
  /// is a point, not finite or outside this rectangle is ignored. When the reservations cover it
  /// entirely, the result is an empty rectangle at its origin.
  public func largestPart(clearOf reservations: [CGRect]) -> CGRect {
    guard isUsable else { return self }
    var candidates = [self]
    for reservation in reservations where reservation.isSplitting {
      candidates = candidates.flatMap { candidate -> [CGRect] in
        let overlap = candidate.intersection(reservation)
        guard overlap.isSplitting else { return [candidate] }
        return [
          CGRect(x: candidate.minX, y: candidate.minY, width: overlap.minX - candidate.minX, height: candidate.height),
          CGRect(x: overlap.maxX, y: candidate.minY, width: candidate.maxX - overlap.maxX, height: candidate.height),
          CGRect(x: candidate.minX, y: candidate.minY, width: candidate.width, height: overlap.minY - candidate.minY),
          CGRect(x: candidate.minX, y: overlap.maxY, width: candidate.width, height: candidate.maxY - overlap.maxY)
        ].filter(\.isUsable)
      }
    }
    return candidates.max { lhs, rhs in
      let lhsArea = lhs.width * lhs.height
      let rhsArea = rhs.width * rhs.height
      if lhsArea != rhsArea { return lhsArea < rhsArea }
      if lhs.minY != rhs.minY { return lhs.minY > rhs.minY }
      return lhs.minX > rhs.minX
    } ?? CGRect(origin: origin, size: .zero)
  }

  /// The part of this rectangle before `fold`: the leading page of a book, in coordinates mirrored
  /// for right-to-left layouts.
  public func pane(before fold: CGRect) -> CGRect {
    CGRect(x: minX, y: minY, width: max(0, fold.minX - minX), height: height)
  }

  /// The first of `divisions` that splits this rectangle into an upper and a lower part, clipped
  /// to it: a band wider than tall, spanning its width, inside its top and bottom. A hinge may be
  /// a line with no thickness.
  public func tabletopFold(among divisions: [CGRect]) -> CGRect? {
    divisions
      .map { $0.intersection(self) }
      .first { division in
        !division.isNull
          && division.width > division.height
          && division.minX <= minX && division.maxX >= maxX
          && division.minY > minY && division.maxY < maxY
      }
  }
}

private extension CGRect {
  var isUsable: Bool {
    isFinite && width > 0 && height > 0
  }

  /// A line counts: a hinge may have no thickness.
  var isSplitting: Bool {
    isFinite && (width > 0 || height > 0)
  }

  var isFinite: Bool {
    !isNull && [minX, minY, maxX, maxY].allSatisfy(\.isFinite)
  }
}
