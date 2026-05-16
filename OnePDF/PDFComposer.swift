//
//  PDFComposer.swift
//  OnePDF
//
//  Created by Codex on 5/16/26.
//

import Foundation
import UIKit

enum PDFComposerError: LocalizedError, Equatable {
    case emptyInput
    case invalidImageSize

    var errorDescription: String? {
        switch self {
        case .emptyInput:
            "There are no pages to export."
        case .invalidImageSize:
            "OnePDF could not read one of the scanned pages."
        }
    }
}

enum PDFComposer {
    static func writePDF(
        from images: [UIImage],
        directory: URL = FileManager.default.temporaryDirectory,
        filename: String = "OnePDF-\(Self.timestamp()).pdf"
    ) throws -> URL {
        guard !images.isEmpty else {
            throw PDFComposerError.emptyInput
        }

        let outputURL = directory.appendingPathComponent(filename)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? FileManager.default.removeItem(at: outputURL)

        let boundsByPage = try images.map { try pageBounds(for: $0) }
        let firstPageBounds = boundsByPage[0]
        let renderer = UIGraphicsPDFRenderer(bounds: firstPageBounds)

        try renderer.writePDF(to: outputURL) { context in
            for (image, bounds) in zip(images, boundsByPage) {
                context.beginPage(withBounds: bounds, pageInfo: [:])
                image.draw(in: bounds)
            }
        }

        return outputURL
    }

    private static func pageBounds(for image: UIImage) throws -> CGRect {
        guard image.size.width > 0, image.size.height > 0 else {
            throw PDFComposerError.invalidImageSize
        }

        return CGRect(origin: .zero, size: image.size)
    }

    private static func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HH.mm.ss"
        return formatter.string(from: Date())
    }
}
