//
//  PDFComposerTests.swift
//  OnePDFTests
//
//  Created by Codex on 5/16/26.
//

import PDFKit
import UIKit
import XCTest
@testable import OnePDF

final class PDFComposerTests: XCTestCase {
    func testCreatesPDFForOnePage() throws {
        let image = Self.makeImage()
        let url = try PDFComposer.writePDF(from: [image], directory: temporaryDirectory(), filename: "one-page.pdf")

        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        XCTAssertEqual(PDFDocument(url: url)?.pageCount, 1)
    }

    func testCreatesPDFWithExpectedPageCount() throws {
        let images = [Self.makeImage(.red), Self.makeImage(.blue), Self.makeImage(.green)]
        let url = try PDFComposer.writePDF(from: images, directory: temporaryDirectory(), filename: "three-pages.pdf")

        XCTAssertEqual(PDFDocument(url: url)?.pageCount, 3)
    }

    func testEmptyInputThrowsControlledFailure() {
        XCTAssertThrowsError(try PDFComposer.writePDF(from: [], directory: temporaryDirectory(), filename: "empty.pdf")) { error in
            XCTAssertEqual(error as? PDFComposerError, .emptyInput)
        }
    }

    func testTemporaryPDFURLExistsBeforeSharing() throws {
        let url = try PDFComposer.writePDF(from: [Self.makeImage()], directory: temporaryDirectory(), filename: "share.pdf")

        XCTAssertTrue(url.isFileURL)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
    }

    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
    }

    private static func makeImage(_ color: UIColor = .black) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 120, height: 160))
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 120, height: 160))
        }
    }
}
