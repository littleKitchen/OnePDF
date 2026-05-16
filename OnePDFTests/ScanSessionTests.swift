//
//  ScanSessionTests.swift
//  OnePDFTests
//
//  Created by Codex on 5/16/26.
//

import UIKit
import XCTest
@testable import OnePDF

@MainActor
final class ScanSessionTests: XCTestCase {
    func testResetClearsPagesAndGeneratedPDFURL() {
        let session = ScanSession()
        session.replacePages(with: [Self.makeImage()])
        session.setPDFURL(URL(fileURLWithPath: "/tmp/test.pdf"))

        session.reset()

        XCTAssertTrue(session.pages.isEmpty)
        XCTAssertNil(session.pdfURL)
    }

    func testDeletePageUpdatesExportInput() {
        let session = ScanSession()
        session.replacePages(with: [Self.makeImage(.red), Self.makeImage(.blue)])
        let firstPageID = session.pages[0].id

        session.deletePage(id: firstPageID)

        XCTAssertEqual(session.pages.count, 1)
        XCTAssertNotEqual(session.pages.first?.id, firstPageID)
        XCTAssertNil(session.pdfURL)
    }

    func testFinalPageDeleteClearsSessionWhenConfirmed() throws {
        let session = ScanSession()
        session.replacePages(with: [Self.makeImage()])
        let onlyPageID = try XCTUnwrap(session.pages.first?.id)

        session.deletePage(id: onlyPageID)

        XCTAssertTrue(session.pages.isEmpty)
        XCTAssertNil(session.pdfURL)
    }

    private static func makeImage(_ color: UIColor = .black) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 80, height: 100))
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 80, height: 100))
        }
    }
}
