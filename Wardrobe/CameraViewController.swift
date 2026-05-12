//
//  CameraViewController.swift
//  end
//
//  Created by geu on 19/02/26.
//
//  CameraViewController.swift
import UIKit
import AVFoundation
import Vision

enum CameraMode {
    case addClothing
    case virtualTry
}
class CameraViewController: UIViewController {

    @IBOutlet var previewView: UIView!
    var captureSession: AVCaptureSession!
        var previewLayer: AVCaptureVideoPreviewLayer!
        var photoOutput = AVCapturePhotoOutput()
        var onImageCaptured: ((UIImage) -> Void)?
        var cameraMode: CameraMode = .addClothing

        // MARK: - Live feedback UI
        private var lightingLabel: UILabel!
        private var detectionLabel: UILabel!
        private var captureButton: UIButton!
        private var detectionOverlay: CAShapeLayer!

        // Vision
        private var visionRequest: VNDetectRectanglesRequest!
        private var videoDataOutput = AVCaptureVideoDataOutput()
        private let visionQueue = DispatchQueue(label: "com.app.visionQueue")

        // State
        private var itemDetected = false
        private var lightingGood = false

        // MARK: - Lifecycle
        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = .black
            setupCamera()
            setupDetectionOverlay()
            setupStatusBar()
            setupCaptureButton()
            setupCancelButton()
            setupVision()
            showGuidanceCard()
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            previewLayer?.frame = previewView.bounds
            detectionOverlay?.frame = previewView.bounds
        }

        // MARK: - Camera Setup
        func setupCamera() {
            captureSession = AVCaptureSession()
            captureSession.sessionPreset = .photo

            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                       for: .video,
                                                       position: .back) else { return }

            do {
                let input = try AVCaptureDeviceInput(device: camera)
                if captureSession.canAddInput(input) { captureSession.addInput(input) }
                if captureSession.canAddOutput(photoOutput) { captureSession.addOutput(photoOutput) }

                // Video output for Vision processing
                videoDataOutput.setSampleBufferDelegate(self, queue: visionQueue)
                videoDataOutput.alwaysDiscardsLateVideoFrames = true
                if captureSession.canAddOutput(videoDataOutput) {
                    captureSession.addOutput(videoDataOutput)
                }

                previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
                previewLayer.videoGravity = .resizeAspectFill
                previewLayer.frame = previewView.bounds
                previewView.layer.addSublayer(previewLayer)

                DispatchQueue.global(qos: .userInitiated).async {
                    self.captureSession.startRunning()
                }
            } catch {
                print("Camera setup error:", error)
            }
        }

        // MARK: - Vision Setup
        private func setupVision() {
            visionRequest = VNDetectRectanglesRequest { [weak self] request, error in
                guard let self = self,
                      let results = request.results as? [VNRectangleObservation],
                      let best = results.first else {
                    DispatchQueue.main.async { self?.updateDetection(found: false) }
                    return
                }
                // Only count as detected if rectangle is big enough (clothing item, not background noise)
                let area = best.boundingBox.width * best.boundingBox.height
                DispatchQueue.main.async {
                    self.updateDetection(found: area > 0.08, rect: best)
                }
            }
            visionRequest.minimumAspectRatio = 0.2
            visionRequest.maximumAspectRatio = 1.0
            visionRequest.minimumSize = 0.1
            visionRequest.maximumObservations = 1
            visionRequest.minimumConfidence = 0.7
        }

        // MARK: - Detection Overlay (green box around clothing)
        private func setupDetectionOverlay() {
            detectionOverlay = CAShapeLayer()
            detectionOverlay.strokeColor = UIColor.green.cgColor
            detectionOverlay.lineWidth = 3
            detectionOverlay.fillColor = UIColor.clear.cgColor
            detectionOverlay.lineDashPattern = [8, 4]
            detectionOverlay.frame = previewView.bounds
            previewView.layer.addSublayer(detectionOverlay)
        }

        private func drawDetectionBox(_ observation: VNRectangleObservation?) {
            guard let obs = observation else {
                detectionOverlay.path = nil
                return
            }
            let bounds = previewView.bounds
            // Flip Y coordinate (Vision coords are bottom-left origin, UIKit top-left)
            let x = obs.boundingBox.origin.x * bounds.width
            let y = (1 - obs.boundingBox.origin.y - obs.boundingBox.height) * bounds.height
            let w = obs.boundingBox.width * bounds.width
            let h = obs.boundingBox.height * bounds.height
            let rect = CGRect(x: x, y: y, width: w, height: h)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: 12)
            detectionOverlay.path = path.cgPath
        }

        // MARK: - Status Bar (lighting + detection)
        private func setupStatusBar() {
            let bar = UIView()
            bar.translatesAutoresizingMaskIntoConstraints = false
            bar.backgroundColor = UIColor.black.withAlphaComponent(0.55)
            bar.layer.cornerRadius = 14
            view.addSubview(bar)

            lightingLabel = UILabel()
            lightingLabel.translatesAutoresizingMaskIntoConstraints = false
            lightingLabel.text = "💡 Checking light..."
            lightingLabel.textColor = .white
            lightingLabel.font = .systemFont(ofSize: 13, weight: .semibold)

            detectionLabel = UILabel()
            detectionLabel.translatesAutoresizingMaskIntoConstraints = false
            detectionLabel.text = "📐 Point at clothing"
            detectionLabel.textColor = .white
            detectionLabel.font = .systemFont(ofSize: 13, weight: .semibold)

            let stack = UIStackView(arrangedSubviews: [lightingLabel, detectionLabel])
            stack.axis = .vertical
            stack.spacing = 4
            stack.translatesAutoresizingMaskIntoConstraints = false
            bar.addSubview(stack)

            NSLayoutConstraint.activate([
                bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
                bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
                bar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),

                stack.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 14),
                stack.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -14),
                stack.topAnchor.constraint(equalTo: bar.topAnchor, constant: 10),
                stack.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -10),
            ])
        }

        // Called from Vision queue result (already dispatched to main)
        private func updateDetection(found: Bool, rect: VNRectangleObservation? = nil) {
            itemDetected = found
            detectionLabel.text = found ? "✅ Item detected" : "📐 Point at clothing item"
            detectionLabel.textColor = found ? UIColor(red: 0.2, green: 1, blue: 0.4, alpha: 1) : .white
            drawDetectionBox(found ? rect : nil)
            updateCaptureButton()
        }

        private func updateLighting(good: Bool) {
            lightingGood = good
            lightingLabel.text = good ? "☀️ Good lighting" : "💡 Too dark — move to brighter light"
            lightingLabel.textColor = good ? UIColor(red: 0.2, green: 1, blue: 0.4, alpha: 1) : UIColor(red: 1, green: 0.8, blue: 0.2, alpha: 1)
            updateCaptureButton()
        }

        private func updateCaptureButton() {
            let ready = itemDetected && lightingGood
            captureButton.alpha = ready ? 1.0 : 0.5
            // Don't fully disable — user can still force capture
        }

        // MARK: - Capture & Cancel Buttons
        func setupCaptureButton() {
            let ring = UIView()
            ring.translatesAutoresizingMaskIntoConstraints = false
            ring.layer.cornerRadius = 40
            ring.layer.borderWidth = 3
            ring.layer.borderColor = UIColor.white.cgColor
            ring.backgroundColor = .clear
            view.addSubview(ring)

            captureButton = UIButton()
            captureButton.translatesAutoresizingMaskIntoConstraints = false
            captureButton.layer.cornerRadius = 30
            captureButton.backgroundColor = .white
            captureButton.alpha = 0.5
            captureButton.addTarget(self, action: #selector(capturePhoto), for: .touchUpInside)
            view.addSubview(captureButton)

            NSLayoutConstraint.activate([
                ring.widthAnchor.constraint(equalToConstant: 80),
                ring.heightAnchor.constraint(equalToConstant: 80),
                ring.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                ring.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),

                captureButton.widthAnchor.constraint(equalToConstant: 60),
                captureButton.heightAnchor.constraint(equalToConstant: 60),
                captureButton.centerXAnchor.constraint(equalTo: ring.centerXAnchor),
                captureButton.centerYAnchor.constraint(equalTo: ring.centerYAnchor),
            ])
        }

        func setupCancelButton() {
            let button = UIButton(type: .system)
            button.translatesAutoresizingMaskIntoConstraints = false
            button.setTitle("Cancel", for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
            button.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
            view.addSubview(button)

            NSLayoutConstraint.activate([
                button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
                button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -44),
            ])
        }

        // MARK: - One-time Guidance Card (shown on first open)
        private func showGuidanceCard() {
            let dim = UIView()
            dim.translatesAutoresizingMaskIntoConstraints = false
            dim.backgroundColor = UIColor.black.withAlphaComponent(0.55)
            dim.tag = 100
            view.addSubview(dim)

            let card = UIView()
            card.translatesAutoresizingMaskIntoConstraints = false
            card.backgroundColor = UIColor(red: 0.22, green: 0.10, blue: 0.40, alpha: 0.95)
            card.layer.cornerRadius = 24
            dim.addSubview(card)

            let icon = UILabel()
            icon.translatesAutoresizingMaskIntoConstraints = false
            icon.text = "📸"
            icon.font = .systemFont(ofSize: 40)
            icon.textAlignment = .center

            let title = UILabel()
            title.translatesAutoresizingMaskIntoConstraints = false
            title.text = cameraMode == .addClothing ? "Perfect Clothing Shot" : "Clothing Photo Guide"
            title.font = .boldSystemFont(ofSize: 18)
            title.textColor = .white
            title.textAlignment = .center

            let body = UILabel()
            body.translatesAutoresizingMaskIntoConstraints = false
            body.text = "Lay item flat or hang it up.\nThe camera will detect it automatically.\nCapture button glows when ready."
            body.font = .systemFont(ofSize: 14)
            body.textColor = UIColor.white.withAlphaComponent(0.85)
            body.textAlignment = .center
            body.numberOfLines = 0

            let btn = UIButton(type: .system)
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.setTitle("Got it", for: .normal)
            btn.setTitleColor(.white, for: .normal)
            btn.titleLabel?.font = .boldSystemFont(ofSize: 15)
            btn.backgroundColor = UIColor.white.withAlphaComponent(0.18)
            btn.layer.cornerRadius = 18
            btn.addTarget(self, action: #selector(dismissCard), for: .touchUpInside)

            card.addSubview(icon)
            card.addSubview(title)
            card.addSubview(body)
            card.addSubview(btn)

            NSLayoutConstraint.activate([
                dim.topAnchor.constraint(equalTo: view.topAnchor),
                dim.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                dim.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                dim.trailingAnchor.constraint(equalTo: view.trailingAnchor),

                card.centerXAnchor.constraint(equalTo: dim.centerXAnchor),
                card.centerYAnchor.constraint(equalTo: dim.centerYAnchor),
                card.leadingAnchor.constraint(equalTo: dim.leadingAnchor, constant: 32),
                card.trailingAnchor.constraint(equalTo: dim.trailingAnchor, constant: -32),

                icon.topAnchor.constraint(equalTo: card.topAnchor, constant: 28),
                icon.centerXAnchor.constraint(equalTo: card.centerXAnchor),

                title.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 10),
                title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
                title.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),

                body.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
                body.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
                body.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),

                btn.topAnchor.constraint(equalTo: body.bottomAnchor, constant: 22),
                btn.centerXAnchor.constraint(equalTo: card.centerXAnchor),
                btn.widthAnchor.constraint(equalToConstant: 110),
                btn.heightAnchor.constraint(equalToConstant: 38),
                btn.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24),
            ])
        }

        @objc private func dismissCard() {
            guard let dim = view.viewWithTag(100) else { return }
            UIView.animate(withDuration: 0.25) { dim.alpha = 0 } completion: { _ in
                dim.removeFromSuperview()
            }
        }

        // MARK: - Capture
        @objc func capturePhoto() {
            let settings = AVCapturePhotoSettings()
            settings.flashMode = .auto
            photoOutput.capturePhoto(with: settings, delegate: self)
        }

        @objc func cancelTapped() {
            DispatchQueue.global(qos: .userInitiated).async { self.captureSession.stopRunning() }
            navigationController?.popViewController(animated: true)
        }
    }

    // MARK: - AVCapturePhotoCaptureDelegate
    extension CameraViewController: AVCapturePhotoCaptureDelegate {
        func photoOutput(_ output: AVCapturePhotoOutput,
                         didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
            guard let data = photo.fileDataRepresentation(),
                  let image = UIImage(data: data) else { return }
            DispatchQueue.global(qos: .userInitiated).async { self.captureSession.stopRunning() }
            onImageCaptured?(image)
            navigationController?.popViewController(animated: true)
        }
    }

    // MARK: - AVCaptureVideoDataOutputSampleBufferDelegate (Vision + Lighting)
    extension CameraViewController: AVCaptureVideoDataOutputSampleBufferDelegate {
        func captureOutput(_ output: AVCaptureOutput,
                           didOutput sampleBuffer: CMSampleBuffer,
                           from connection: AVCaptureConnection) {

            // 1. LIGHTING CHECK via AVCaptureDevice ISO
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
                let iso = device.iso
                let exposure = device.exposureDuration.seconds
                // Good light = low ISO (below 800) or short exposure
                let good = iso < 800 || exposure < 0.05
                DispatchQueue.main.async { self.updateLighting(good: good) }
            }

            // 2. RECTANGLE DETECTION via Vision
            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer,
                                                orientation: .right, options: [:])
            try? handler.perform([visionRequest])
        }
    }
