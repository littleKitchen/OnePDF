//
//  ScanSession.swift
//  OnePDF
//
//  Created by Codex on 5/16/26.
//

import Combine
import Foundation
import UIKit

struct ScannedPage: Identifiable, Equatable {
    let id: UUID
    let image: UIImage

    init(id: UUID = UUID(), image: UIImage) {
        self.id = id
        self.image = image
    }

    static func == (lhs: ScannedPage, rhs: ScannedPage) -> Bool {
        lhs.id == rhs.id
    }
}

@MainActor
final class ScanSession: ObservableObject {
    @Published private(set) var pages: [ScannedPage] = []
    @Published private(set) var pdfURL: URL?
    @Published private(set) var errorMessage: String?

    var isEmpty: Bool {
        pages.isEmpty
    }

    func replacePages(with images: [UIImage]) {
        pages = images.map { ScannedPage(image: $0) }
        pdfURL = nil
        errorMessage = nil
    }

    func deletePage(id: ScannedPage.ID) {
        pages.removeAll { $0.id == id }
        pdfURL = nil
    }

    func setPDFURL(_ url: URL?) {
        pdfURL = url
    }

    func setError(_ message: String) {
        errorMessage = message
    }

    func clearError() {
        errorMessage = nil
    }

    func reset() {
        pages = []
        pdfURL = nil
        errorMessage = nil
    }
}
