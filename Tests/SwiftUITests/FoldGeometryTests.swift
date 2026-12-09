import CoreGraphics
import DuckSwiftUI
import Testing

// Frames are in mirrored coordinates, as SwiftUI places views: `minX` is the leading edge.

/// An unfolded iPhone Duo held upright, and its hinge.
private let display = CGRect(x: 0, y: 0, width: 669, height: 871)
private let hinge = CGRect(x: 322, y: 0, width: 24, height: 871)

/// A 200 × 100 window, as an unfolded iPhone Duo held on its side.
private let window = CGRect(x: 0, y: 0, width: 200, height: 100)

struct FoldGeometryTests {
  struct BookFold {
    @Test func `a hinge across the height is a book fold`() {
      #expect(display.bookFold(among: [hinge]) == hinge)
    }

    @Test func `a hinge with no width is a book fold at its line`() {
      let line = CGRect(x: 334.5, y: 0, width: 0, height: 871)
      #expect(display.bookFold(among: [line]) == line)
    }

    @Test func `no fold, or a tabletop one, is no book fold`() {
      #expect(display.bookFold(among: []) == nil)
      #expect(display.bookFold(among: [CGRect(x: 0, y: 420, width: 669, height: 24)]) == nil)
    }

    // Catches accepting a band that leaves the display in one piece: short of its height,
    // outside it, or on its leading edge.
    @Test(arguments: [
      CGRect(x: 322, y: 100, width: 24, height: 400),
      CGRect(x: 700, y: 0, width: 24, height: 871),
      CGRect(x: 0, y: 0, width: 0, height: 871)
    ])
    func `divisions that don't part the display are ignored`(division: CGRect) {
      #expect(display.bookFold(among: [division]) == nil)
    }

    // Catches picking the last or the widest match instead of the first the system reports.
    @Test func `of two book folds the first is the fold`() {
      let other = CGRect(x: 500, y: 0, width: 24, height: 871)
      #expect(display.bookFold(among: [hinge, other]) == hinge)
    }
  }

  struct TabletopFold {
    @Test func `a hinge across the width is a tabletop fold, a book one is not`() {
      let tabletop = CGRect(x: 0, y: 420, width: 669, height: 24)
      #expect(display.tabletopFold(among: [tabletop]) == tabletop)
      #expect(display.tabletopFold(among: [hinge]) == nil)
      #expect(display.tabletopFold(among: [CGRect(x: 100, y: 420, width: 400, height: 24)]) == nil)
    }

    @Test func `a hinge with no height is a tabletop fold at its line`() {
      let line = CGRect(x: 0, y: 435.5, width: 669, height: 0)
      #expect(display.tabletopFold(among: [line]) == line)
    }
  }

  struct Pane {
    @Test func `the leading page ends at the hinge`() {
      #expect(display.pane(before: hinge) == CGRect(x: 0, y: 0, width: 322, height: 871))
    }

    @Test func `a hinge with no width ends the leading page at its line`() {
      let line = CGRect(x: 334.5, y: 0, width: 0, height: 871)
      #expect(display.pane(before: line) == CGRect(x: 0, y: 0, width: 334.5, height: 871))
    }

    // Catches a negative width when the fold lies before the rectangle.
    @Test func `a fold before the rectangle leaves a pane with no width`() {
      let rectangle = CGRect(x: 100, y: 0, width: 200, height: 100)
      let fold = CGRect(x: 50, y: 0, width: 10, height: 100)
      #expect(rectangle.pane(before: fold) == CGRect(x: 100, y: 0, width: 0, height: 100))
    }
  }

  struct LargestPart {
    @Test func `without reservations the whole rectangle is clear`() {
      #expect(window.largestPart(clearOf: []) == window)
    }

    // Catches splitting a rectangle that has no area or isn't finite.
    @Test func `a rectangle with no area is returned as it is`() {
      let line = CGRect(x: 10, y: 20, width: 0, height: 50)
      #expect(line.largestPart(clearOf: [CGRect(x: 0, y: 30, width: 100, height: 10)]) == line)
    }

    @Test func `reservations outside the rectangle, points or not finite are ignored`() {
      let reservations = [
        CGRect(x: 300, y: 0, width: 20, height: 100),
        CGRect(x: 50, y: 50, width: 0, height: 0),
        .null,
        CGRect(x: CGFloat.nan, y: 0, width: 20, height: 100)
      ]
      #expect(window.largestPart(clearOf: reservations) == window)
    }

    // Catches ignoring a hinge reported with no thickness, which left content across the fold.
    @Test func `a hinge with no thickness splits the rectangle`() {
      let hinge = CGRect(x: 120, y: 0, width: 0, height: 100)
      #expect(window.largestPart(clearOf: [hinge]) == CGRect(x: 0, y: 0, width: 120, height: 100))
    }

    // Catches keeping the part that is smaller, or the one under the fold.
    @Test func `a band past the middle leaves the leading part`() {
      let fold = CGRect(x: 120, y: 0, width: 20, height: 100)
      #expect(window.largestPart(clearOf: [fold]) == CGRect(x: 0, y: 0, width: 120, height: 100))
    }

    @Test func `a band before the middle leaves the trailing part`() {
      let fold = CGRect(x: 40, y: 0, width: 20, height: 100)
      #expect(window.largestPart(clearOf: [fold]) == CGRect(x: 60, y: 0, width: 140, height: 100))
    }

    @Test func `a camera at the top leaves the part below it`() {
      let camera = CGRect(x: 80, y: 0, width: 40, height: 20)
      #expect(window.largestPart(clearOf: [camera]) == CGRect(x: 0, y: 20, width: 200, height: 80))
    }

    @Test func `a band at the bottom leaves the part above it`() {
      let band = CGRect(x: 0, y: 80, width: 200, height: 20)
      #expect(window.largestPart(clearOf: [band]) == CGRect(x: 0, y: 0, width: 200, height: 80))
    }

    @Test func `a centred fold leaves the leading of two equal pages`() {
      let fold = CGRect(x: 90, y: 0, width: 20, height: 100)
      #expect(window.largestPart(clearOf: [fold]) == CGRect(x: 0, y: 0, width: 90, height: 100))
    }

    @Test func `a centred band leaves the upper of two equal parts`() {
      let band = CGRect(x: 0, y: 45, width: 200, height: 10)
      #expect(window.largestPart(clearOf: [band]) == CGRect(x: 0, y: 0, width: 200, height: 45))
    }

    // Catches a tie resolved by the order of the candidates: the trailing page (100, 0, 100, 100)
    // comes before the equally large part above the camera.
    @Test func `of two equal parts at the top the leading one wins`() {
      let camera = CGRect(x: 80, y: 50, width: 20, height: 10)
      #expect(window.largestPart(clearOf: [camera]) == CGRect(x: 0, y: 0, width: 200, height: 50))
    }

    // Catches a tie resolved by the order of the candidates: the lower part of the leading page
    // comes before the equally large upper part of the trailing page.
    @Test func `of two equal parts the upper one wins before the leading one`() {
      let fold = CGRect(x: 95, y: 0, width: 10, height: 100)
      let camera = CGRect(x: 0, y: 0, width: 95, height: 40)
      let band = CGRect(x: 105, y: 60, width: 95, height: 40)
      #expect(window.largestPart(clearOf: [fold, camera, band]) == CGRect(x: 105, y: 0, width: 95, height: 60))
    }

    // Catches clearing only the first reservation: the camera on the leading page moves the
    // content to the trailing one.
    @Test func `a fold and a camera on the leading page leave the trailing page`() {
      let fold = CGRect(x: 95, y: 0, width: 10, height: 100)
      let camera = CGRect(x: 0, y: 0, width: 40, height: 20)
      #expect(window.largestPart(clearOf: [fold, camera]) == CGRect(x: 105, y: 0, width: 95, height: 100))
    }

    // Catches returning `.zero`, which would jump to the window's corner from wherever the
    // rectangle was.
    @Test func `a fully covered rectangle leaves an empty one at its origin`() {
      let pane = CGRect(x: 10, y: 20, width: 100, height: 50)
      let cover = CGRect(x: 0, y: 0, width: 200, height: 100)
      #expect(pane.largestPart(clearOf: [cover]) == CGRect(x: 10, y: 20, width: 0, height: 0))
    }
  }
}
