//
//  ContentView.swift
//  OnePDF
//
//  Created by Yuxuan Che on 5/15/26.
//

import AVFoundation
import SwiftUI
import VisionKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var session = ScanSession()

    @State private var hasAutoPresentedScanner = false
    @State private var isShowingScanner = false
    @State private var isShowingShareSheet = false
    @State private var isComposingPDF = false
    @State private var recovery: RecoveryState?
    @State private var pagePendingDeletion: ScannedPage?

#if DEBUG
    private let screenshotMode = ScreenshotMode.current
#endif

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("OnePDF")
                .navigationBarTitleDisplayMode(.inline)
                .background(Color(.systemGroupedBackground))
        }
        .sheet(isPresented: $isShowingScanner) {
            DocumentScannerView(
                onFinish: handleScannedImages,
                onCancel: handleScanCancelled,
                onError: handleScannerError
            )
        }
        .sheet(isPresented: $isShowingShareSheet) {
            if let pdfURL = session.pdfURL {
                ShareSheet(items: [pdfURL]) {
                    session.reset()
                    recovery = nil
                }
            }
        }
        .confirmationDialog(
            "Delete the only page?",
            isPresented: Binding(
                get: { pagePendingDeletion != nil },
                set: { if !$0 { pagePendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete page", role: .destructive) {
                if let pagePendingDeletion {
                    session.deletePage(id: pagePendingDeletion.id)
                    session.reset()
                }
                pagePendingDeletion = nil
            }
            Button("Keep page", role: .cancel) {
                pagePendingDeletion = nil
            }
        } message: {
            Text("This clears the current scan and returns to the empty state.")
        }
        .onAppear(perform: autoPresentScannerIfNeeded)
#if DEBUG
        .onAppear(perform: applyScreenshotModeIfNeeded)
#endif
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                autoPresentScannerIfNeeded()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let recovery {
            RecoveryView(state: recovery, retryAction: retryRecoveryAction)
        } else if session.pages.isEmpty {
            EmptyScanView(scanAction: beginScan)
        } else {
            ResultView(
                session: session,
                isComposingPDF: isComposingPDF,
                shareAction: sharePDF,
                scanAgainAction: beginScan,
                deleteAction: requestDelete
            )
        }
    }

    private func autoPresentScannerIfNeeded() {
#if DEBUG
        guard screenshotMode == nil else { return }
#endif
        guard !hasAutoPresentedScanner, session.pages.isEmpty, recovery == nil else { return }
        hasAutoPresentedScanner = true
        beginScan()
    }

    private func beginScan() {
        recovery = nil

        guard VNDocumentCameraViewController.isSupported else {
            recovery = .scannerUnavailable
            return
        }

        let authorization = AVCaptureDevice.authorizationStatus(for: .video)
        guard authorization != .denied, authorization != .restricted else {
            recovery = .cameraRequired
            return
        }

        isShowingScanner = true
    }

    private func handleScannedImages(_ images: [UIImage]) {
        isShowingScanner = false

        guard !images.isEmpty else {
            session.reset()
            return
        }

        session.replacePages(with: images)
        composePDF()
    }

    private func handleScanCancelled() {
        isShowingScanner = false
        if session.pages.isEmpty {
            session.reset()
        }
    }

    private func handleScannerError(_ error: Error) {
        isShowingScanner = false
        recovery = .scanFailed(message: error.localizedDescription)
    }

    private func composePDF() {
        guard !session.pages.isEmpty else {
            session.reset()
            return
        }

        isComposingPDF = true
        do {
            let url = try PDFComposer.writePDF(from: session.pages.map(\.image))
            session.setPDFURL(url)
            session.clearError()
        } catch PDFComposerError.emptyInput {
            session.reset()
        } catch {
            session.setPDFURL(nil)
            recovery = .exportFailed(message: error.localizedDescription)
        }
        isComposingPDF = false
    }

    private func sharePDF() {
        if session.pdfURL == nil {
            composePDF()
        }

        guard session.pdfURL != nil else {
            recovery = .exportFailed(message: "OnePDF could not create a PDF for sharing.")
            return
        }

        isShowingShareSheet = true
    }

    private func requestDelete(_ page: ScannedPage) {
        if session.pages.count == 1 {
            pagePendingDeletion = page
            return
        }

        session.deletePage(id: page.id)
        composePDF()
    }

    private func retryRecoveryAction() {
        switch recovery {
        case .cameraRequired:
            openSettings()
        case .scannerUnavailable:
            break
        case .scanFailed:
            beginScan()
        case .exportFailed:
            recovery = nil
            composePDF()
        case nil:
            break
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

#if DEBUG
    private func applyScreenshotModeIfNeeded() {
        guard let screenshotMode else { return }

        switch screenshotMode {
        case .empty:
            session.reset()
        case .review:
            session.replacePages(with: ScreenshotFixture.pages())
            composePDF()
        case .share:
            session.replacePages(with: ScreenshotFixture.pages())
            composePDF()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                isShowingShareSheet = true
            }
        }
    }
#endif
}

#if DEBUG
private enum ScreenshotMode: String {
    case empty
    case review
    case share

    static var current: ScreenshotMode? {
        guard let index = ProcessInfo.processInfo.arguments.firstIndex(of: "-OnePDFScreenshotMode") else {
            return nil
        }

        let valueIndex = ProcessInfo.processInfo.arguments.index(after: index)
        guard ProcessInfo.processInfo.arguments.indices.contains(valueIndex) else {
            return nil
        }

        return ScreenshotMode(rawValue: ProcessInfo.processInfo.arguments[valueIndex])
    }
}

private enum ScreenshotFixture {
    static func pages() -> [UIImage] {
        (0..<3).map { index in
            image(page: index + 1)
        }
    }

    private static func image(page: Int) -> UIImage {
        let size = CGSize(width: 900, height: 1200)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))

            UIColor.systemGray5.setFill()
            UIBezierPath(roundedRect: CGRect(x: 72, y: 88, width: 756, height: 54), cornerRadius: 27).fill()

            UIColor.systemGray3.setFill()
            UIBezierPath(roundedRect: CGRect(x: 72, y: 216, width: 560, height: 32), cornerRadius: 16).fill()
            UIBezierPath(roundedRect: CGRect(x: 72, y: 300, width: 690, height: 32), cornerRadius: 16).fill()
            UIBezierPath(roundedRect: CGRect(x: 72, y: 384, width: 612, height: 32), cornerRadius: 16).fill()
            UIBezierPath(roundedRect: CGRect(x: 72, y: 468, width: 720, height: 32), cornerRadius: 16).fill()

            accentColor(page: page).withAlphaComponent(0.12).setFill()
            UIBezierPath(roundedRect: CGRect(x: 72, y: 680, width: 756, height: 170), cornerRadius: 24).fill()

            accentColor(page: page).setFill()
            UIBezierPath(roundedRect: CGRect(x: 124, y: 752, width: 460, height: 28), cornerRadius: 14).fill()

            let text = "Page \(page)"
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 64, weight: .semibold),
                .foregroundColor: UIColor.label
            ]
            text.draw(at: CGPoint(x: 72, y: 1000), withAttributes: attributes)
        }
    }

    private static func accentColor(page: Int) -> UIColor {
        switch page {
        case 1:
            return .systemTeal
        case 2:
            return .systemBlue
        default:
            return .systemOrange
        }
    }
}
#endif

private struct EmptyScanView: View {
    let scanAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "doc.viewfinder")
                .font(.system(size: 42, weight: .regular))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("No PDF yet")
                    .font(.title2.weight(.semibold))
                Text("Scan a document to create one PDF.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: scanAction) {
                Label("Scan again", systemImage: "viewfinder")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityHint("Opens the document scanner.")

            Spacer()
        }
        .padding(16)
    }
}

private struct ResultView: View {
    @ObservedObject var session: ScanSession
    let isComposingPDF: Bool
    let shareAction: () -> Void
    let scanAgainAction: () -> Void
    let deleteAction: (ScannedPage) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 104), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("PDF ready")
                        .font(.title2.weight(.semibold))
                    Text("\(session.pages.count) \(session.pages.count == 1 ? "page" : "pages") scanned")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                Button(action: shareAction) {
                    Label(isComposingPDF ? "Preparing PDF" : "Share PDF", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .disabled(isComposingPDF || session.pdfURL == nil)
                .accessibilityHint("Opens the iOS share sheet for the generated PDF.")

                LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                    ForEach(Array(session.pages.enumerated()), id: \.element.id) { index, page in
                        PageThumbnail(
                            page: page,
                            number: index + 1,
                            deleteAction: { deleteAction(page) }
                        )
                    }
                }

                Button(action: scanAgainAction) {
                    Label("Scan again", systemImage: "viewfinder")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityHint("Adds a new scan session.")
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct PageThumbnail: View {
    let page: ScannedPage
    let number: Int
    let deleteAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Image(uiImage: page.image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color(.separator), lineWidth: 1)
                    }
                    .accessibilityHidden(true)

                Button(role: .destructive, action: deleteAction) {
                    Image(systemName: "trash")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(.regularMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Delete page \(number)")
            }

            Text("Page \(number)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Page \(number)")
    }
}

private struct RecoveryView: View {
    let state: RecoveryState
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: state.symbolName)
                .font(.system(size: 42, weight: .regular))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text(state.title)
                    .font(.title2.weight(.semibold))
                Text(state.message)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            if let actionTitle = state.actionTitle {
                Button(action: retryAction) {
                    Label(actionTitle, systemImage: state.actionSymbolName)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
            }

            Spacer()
        }
        .padding(16)
        .background(Color(.systemGroupedBackground))
        .accessibilityElement(children: .contain)
    }
}

enum RecoveryState: Equatable {
    case cameraRequired
    case scannerUnavailable
    case scanFailed(message: String)
    case exportFailed(message: String)

    var title: String {
        switch self {
        case .cameraRequired:
            "Camera required"
        case .scannerUnavailable:
            "Scanner unavailable"
        case .scanFailed:
            "Scan stopped"
        case .exportFailed:
            "Couldn’t create PDF"
        }
    }

    var message: String {
        switch self {
        case .cameraRequired:
            "Allow camera access in Settings to scan documents."
        case .scannerUnavailable:
            "This device does not support the iOS document scanner."
        case .scanFailed(let message), .exportFailed(let message):
            message
        }
    }

    var actionTitle: String? {
        switch self {
        case .cameraRequired:
            "Open Settings"
        case .scannerUnavailable:
            nil
        case .scanFailed:
            "Scan again"
        case .exportFailed:
            "Try again"
        }
    }

    var symbolName: String {
        switch self {
        case .cameraRequired:
            "camera.fill"
        case .scannerUnavailable:
            "exclamationmark.triangle"
        case .scanFailed:
            "doc.viewfinder"
        case .exportFailed:
            "doc.badge.exclamationmark"
        }
    }

    var actionSymbolName: String {
        switch self {
        case .cameraRequired:
            "gear"
        case .scannerUnavailable:
            "exclamationmark.triangle"
        case .scanFailed:
            "viewfinder"
        case .exportFailed:
            "arrow.clockwise"
        }
    }
}
