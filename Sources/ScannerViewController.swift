import RoomPlan
import UIKit

/// Runs one RoomPlan scan, then saves it as room.json (data for three.js) and room.usdz (3D model).
final class ScannerViewController: UIViewController, RoomCaptureViewDelegate {
    private var captureView: RoomCaptureView!
    private var isScanning = false
    private var finishedRoom: CapturedRoom?

    private let closeButton = UIButton(configuration: .gray())
    private let actionButton = UIButton(configuration: .filled())

    override func viewDidLoad() {
        super.viewDidLoad()

        captureView = RoomCaptureView(frame: view.bounds)
        captureView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        captureView.delegate = self
        view.addSubview(captureView)

        closeButton.setTitle("Close", for: .normal)
        closeButton.addTarget(self, action: #selector(close), for: .touchUpInside)
        actionButton.setTitle("Finish scan", for: .normal)
        actionButton.addTarget(self, action: #selector(finishOrExport), for: .touchUpInside)

        for button in [closeButton, actionButton] {
            button.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(button)
        }
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 12),
            closeButton.leadingAnchor.constraint(equalTo: safe.leadingAnchor, constant: 16),
            actionButton.topAnchor.constraint(equalTo: safe.topAnchor, constant: 12),
            actionButton.trailingAnchor.constraint(equalTo: safe.trailingAnchor, constant: -16),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Also called after the share sheet closes, so only start the first time.
        guard !isScanning, finishedRoom == nil else { return }
        isScanning = true
        UIApplication.shared.isIdleTimerDisabled = true
        captureView.captureSession.run(configuration: RoomCaptureSession.Configuration())
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        UIApplication.shared.isIdleTimerDisabled = false
        stopScanning()
    }

    private func stopScanning() {
        guard isScanning else { return }
        isScanning = false
        captureView.captureSession.stop()
    }

    @objc private func close() {
        dismiss(animated: true)
    }

    @objc private func finishOrExport() {
        if let room = finishedRoom {
            export(room)
        } else {
            actionButton.isEnabled = false
            actionButton.setTitle("Processing…", for: .normal)
            stopScanning()
        }
    }

    // MARK: RoomCaptureViewDelegate

    func captureView(shouldPresent roomDataForProcessing: CapturedRoomData, error: Error?) -> Bool {
        if let error {
            DispatchQueue.main.async { self.showError(error) }
            return false
        }
        return true
    }

    func captureView(didPresent processedResult: CapturedRoom, error: Error?) {
        DispatchQueue.main.async {
            if let error {
                self.showError(error)
                return
            }
            self.finishedRoom = processedResult
            self.actionButton.isEnabled = true
            self.actionButton.setTitle("Export", for: .normal)
        }
    }

    // MARK: Export

    private func export(_ room: CapturedRoom) {
        do {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
            let folder = FileManager.default
                .urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("scan_\(formatter.string(from: Date()))")
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

            let jsonURL = folder.appendingPathComponent("room.json")
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try encoder.encode(room).write(to: jsonURL)

            let usdzURL = folder.appendingPathComponent("room.usdz")
            try room.export(to: usdzURL, exportOptions: .parametric)

            let share = UIActivityViewController(activityItems: [jsonURL, usdzURL], applicationActivities: nil)
            present(share, animated: true)
        } catch {
            showError(error)
        }
    }

    private func showError(_ error: Error) {
        actionButton.isEnabled = finishedRoom != nil
        let alert = UIAlertController(
            title: "Something went wrong", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
