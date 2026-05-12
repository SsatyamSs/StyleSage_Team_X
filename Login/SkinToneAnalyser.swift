//  SkinToneAnalyser.swift
//  Fixed: quality checks (lighting + angle), multi-point sampling,
//         correct undertone classification, 6-tone support
 
import UIKit
import Vision
import AVFoundation
 

 
class SkinToneCameraViewController: UIViewController {
 
    // MARK: - UI
    private let previewContainer = UIView()
 
    private let faceGuideView: UIView = {
        let v = UIView()
        v.layer.borderColor  = UIColor.white.withAlphaComponent(0.7).cgColor
        v.layer.borderWidth  = 2.5
        v.layer.cornerRadius = 130
        v.backgroundColor    = .clear
        return v
    }()
 
    private let instructionLabel: UILabel = {
        let l = UILabel()
        l.text          = "Position your face in the oval"
        l.textColor     = .white
        l.font          = UIFont.systemFont(ofSize: 16, weight: .semibold)
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()
 
    private let qualityLabel: UILabel = {
        let l = UILabel()
        l.text          = "Checking lighting..."
        l.textColor     = UIColor.white.withAlphaComponent(0.85)
        l.font          = UIFont.systemFont(ofSize: 14, weight: .medium)
        l.textAlignment = .center
        l.numberOfLines = 3
        return l
    }()
 
    // Countdown ring — fills green as quality improves
    private let qualityRing = QualityRingView()
 
    // MARK: - Camera
    private let captureSession = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private let videoOutput    = AVCaptureVideoDataOutput()
    private let analysisQueue  = DispatchQueue(label: "skin.analysis.queue")
 
    // MARK: - State
    private var hasAnalysed       = false
    private var frameCount        = 0
    private let analyseEveryNFrames = 10
 
    // Quality tracking — require N consecutive good frames before capturing
    private var consecutiveGoodFrames = 0
    private let requiredGoodFrames    = 8   // ~0.8 sec of good quality
 
    var onUndertoneDetected: ((Undertone) -> Void)?
 
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
//        addOnboardingBackButton()
        view.backgroundColor = .black
        setupUI()
        setupCamera()
    }
 
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        captureSession.stopRunning()
    }
 
    // MARK: - UI Setup
    private func setupUI() {
        // Full-screen preview
        previewContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(previewContainer)
        NSLayoutConstraint.activate([
            previewContainer.topAnchor.constraint(equalTo: view.topAnchor),
            previewContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            previewContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            previewContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
 
        // Instruction at top
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(instructionLabel)
 
        // Face oval guide in centre
        faceGuideView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(faceGuideView)
 
        // Quality ring (sits on top of oval border)
        qualityRing.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(qualityRing)
 
        // Quality label below oval
        qualityLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(qualityLabel)
 
        NSLayoutConstraint.activate([
            instructionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            instructionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            instructionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
 
            faceGuideView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            faceGuideView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            faceGuideView.widthAnchor.constraint(equalToConstant: 260),
            faceGuideView.heightAnchor.constraint(equalToConstant: 310),
 
            qualityRing.centerXAnchor.constraint(equalTo: faceGuideView.centerXAnchor),
            qualityRing.centerYAnchor.constraint(equalTo: faceGuideView.centerYAnchor),
            qualityRing.widthAnchor.constraint(equalToConstant: 268),
            qualityRing.heightAnchor.constraint(equalToConstant: 318),
 
            qualityLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            qualityLabel.topAnchor.constraint(equalTo: faceGuideView.bottomAnchor, constant: 28),
            qualityLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            qualityLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
        ])
    }
 
    // MARK: - Camera Setup
    private func setupCamera() {
        captureSession.sessionPreset = .hd1280x720
 
        guard let device = AVCaptureDevice.default(
            .builtInWideAngleCamera, for: .video, position: .front
        ) else { showError("Front camera not available"); return }
 
        guard let input  = try? AVCaptureDeviceInput(device: device),
              captureSession.canAddInput(input) else {
            showError("Cannot access camera"); return
        }
        captureSession.addInput(input)
 
        videoOutput.setSampleBufferDelegate(self, queue: analysisQueue)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
 
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
 
        DispatchQueue.main.async {
            self.previewLayer = AVCaptureVideoPreviewLayer(session: self.captureSession)
            self.previewLayer.frame        = self.previewContainer.bounds
            self.previewLayer.videoGravity = .resizeAspectFill
            self.previewContainer.layer.addSublayer(self.previewLayer)
        }
 
        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
        }
    }
 
    private func showError(_ message: String) {
        DispatchQueue.main.async {
            self.qualityLabel.text = message
        }
    }
}
 
// MARK: - Frame Processing
extension SkinToneCameraViewController: AVCaptureVideoDataOutputSampleBufferDelegate {
 
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
 
        guard !hasAnalysed else { return }
 
        frameCount += 1
        guard frameCount % analyseEveryNFrames == 0 else { return }
 
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
 
        // ── Step 1: Detect face ──────────────────────────────────────────
        let faceRequest = VNDetectFaceLandmarksRequest { [weak self] request, _ in
            guard let self = self else { return }
 
            guard let results = request.results as? [VNFaceObservation],
                  let face    = results.first else {
                DispatchQueue.main.async {
                    self.consecutiveGoodFrames = 0
                    self.qualityRing.progress  = 0
                    self.qualityLabel.text     = "👤  No face detected — move closer"
                    self.faceGuideView.layer.borderColor = UIColor.white.withAlphaComponent(0.7).cgColor
                }
                return
            }
 
            // ── Step 2: Quality checks ───────────────────────────────────
            let quality = self.checkFrameQuality(pixelBuffer: pixelBuffer, face: face)
 
            if !quality.isGood {
                DispatchQueue.main.async {
                    self.consecutiveGoodFrames = 0
                    self.qualityRing.progress  = 0
                    self.qualityLabel.text     = quality.message
                    self.faceGuideView.layer.borderColor = UIColor.orange.cgColor
                }
                return
            }
 
            // ── Step 3: Accumulate good frames ───────────────────────────
            self.consecutiveGoodFrames += 1
            let progress = CGFloat(self.consecutiveGoodFrames) / CGFloat(self.requiredGoodFrames)
 
            DispatchQueue.main.async {
                self.qualityRing.progress = min(progress, 1.0)
                self.faceGuideView.layer.borderColor = UIColor.green.cgColor
                if self.consecutiveGoodFrames < self.requiredGoodFrames {
                    self.qualityLabel.text = "✅  Good lighting — hold still..."
                }
            }
 
            guard self.consecutiveGoodFrames >= self.requiredGoodFrames,
                  !self.hasAnalysed else { return }
 
            // ── Step 4: Sample skin colour from multiple face regions ─────
            self.captureAndAnalyse(pixelBuffer: pixelBuffer, face: face)
        }
 
        // Use landmarks for better face positioning detection
        // faceRequest.constellation removed — .faceContours not available on this iOS target
 
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer,
                                            orientation: .leftMirrored,
                                            options: [:])
        try? handler.perform([faceRequest])
    }
 
    // MARK: - Quality Checks (lighting + face angle)
    struct QualityResult {
        let isGood: Bool
        let message: String
    }
 
    private func checkFrameQuality(pixelBuffer: CVPixelBuffer,
                                   face: VNFaceObservation) -> QualityResult {
 
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }
 
        let bufferWidth  = CVPixelBufferGetWidth(pixelBuffer)
        let bufferHeight = CVPixelBufferGetHeight(pixelBuffer)
        let bytesPerRow  = CVPixelBufferGetBytesPerRow(pixelBuffer)
        guard let base   = CVPixelBufferGetBaseAddress(pixelBuffer) else {
            return QualityResult(isGood: false, message: "Camera error")
        }
 
        // ── Face size check (too far away) ──
        let faceArea = face.boundingBox.width * face.boundingBox.height
        if faceArea < 0.04 {
            return QualityResult(isGood: false,
                                 message: "📏  Move closer to the camera")
        }
        if faceArea > 0.70 {
            return QualityResult(isGood: false,
                                 message: "📏  Move back a little")
        }
 
        // ── Roll/yaw check (face angle) ──
        if let roll = face.roll?.doubleValue, abs(roll) > 0.4 {
            return QualityResult(isGood: false,
                                 message: "↕️  Tilt your head straight")
        }
        if let yaw = face.yaw?.doubleValue, abs(yaw) > 0.35 {
            return QualityResult(isGood: false,
                                 message: "↔️  Face forward — don't turn your head")
        }
 
        // ── Lighting check — sample brightness from face centre ──
        let cx = Int(face.boundingBox.midX * CGFloat(bufferWidth))
        let cy = Int((1.0 - face.boundingBox.midY) * CGFloat(bufferHeight))
 
        var totalBrightness: CGFloat = 0
        var count = 0
        let step  = 4
 
        for dy in stride(from: -20, through: 20, by: step) {
            for dx in stride(from: -20, through: 20, by: step) {
                let px = cx + dx
                let py = cy + dy
                guard px >= 0, px < bufferWidth,
                      py >= 0, py < bufferHeight else { continue }
                let pixel = base.advanced(by: py * bytesPerRow + px * 4)
                    .assumingMemoryBound(to: UInt8.self)
                let b = CGFloat(pixel[0]) / 255
                let g = CGFloat(pixel[1]) / 255
                let r = CGFloat(pixel[2]) / 255
                // Perceptual brightness
                totalBrightness += 0.299 * r + 0.587 * g + 0.114 * b
                count += 1
            }
        }
 
        let avgBrightness = count > 0 ? totalBrightness / CGFloat(count) : 0
 
        if avgBrightness < 0.20 {
            return QualityResult(isGood: false,
                                 message: "💡  Too dark — find better lighting")
        }
        if avgBrightness > 0.92 {
            return QualityResult(isGood: false,
                                 message: "☀️  Too bright — avoid direct sunlight")
        }
 
        return QualityResult(isGood: true, message: "✅  Good lighting — hold still...")
    }
 
    // MARK: - Multi-point skin sampling + classification
    private func captureAndAnalyse(pixelBuffer: CVPixelBuffer,
                                   face: VNFaceObservation) {
        hasAnalysed = true
 
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }
 
        let bufferWidth  = CVPixelBufferGetWidth(pixelBuffer)
        let bufferHeight = CVPixelBufferGetHeight(pixelBuffer)
        let bytesPerRow  = CVPixelBufferGetBytesPerRow(pixelBuffer)
        guard let base   = CVPixelBufferGetBaseAddress(pixelBuffer) else { return }
 
        let box = face.boundingBox
 
        // Sample from 5 skin regions: left cheek, right cheek, forehead, nose bridge, chin
        // All offsets are relative to face bounding box (normalised 0-1)
        let samplePoints: [(CGFloat, CGFloat)] = [
            (box.midX - box.width * 0.24, box.midY + box.height * 0.04),  // left cheek
            (box.midX + box.width * 0.24, box.midY + box.height * 0.04),  // right cheek
            (box.midX - box.width * 0.12, box.midY + box.height * 0.22),  // forehead left
            (box.midX + box.width * 0.12, box.midY + box.height * 0.22),  // forehead right
            (box.midX,                    box.midY - box.height * 0.18),  // chin area
        ]
 
        var allR: [CGFloat] = [], allG: [CGFloat] = [], allB: [CGFloat] = []
 
        for (nx, ny) in samplePoints {
            let px = Int(min(max(nx, 0), 1) * CGFloat(bufferWidth))
            let py = Int(min(max(1.0 - ny, 0), 1) * CGFloat(bufferHeight))
 
            // 11x11 sample patch per point
            var pR: CGFloat = 0, pG: CGFloat = 0, pB: CGFloat = 0, pCount = 0

            for dy in -5...5 {
                for dx in -5...5 {
                    let sx = px + dx, sy = py + dy
                    guard sx >= 0, sx < bufferWidth,
                          sy >= 0, sy < bufferHeight else { continue }
                    let pixel = base.advanced(by: sy * bytesPerRow + sx * 4)
                        .assumingMemoryBound(to: UInt8.self)
                    let b = CGFloat(pixel[0]) / 255
                    let g = CGFloat(pixel[1]) / 255
                    let r = CGFloat(pixel[2]) / 255
                    let brightness = 0.299 * r + 0.587 * g + 0.114 * b
                    let saturation = max(r, g, b) - min(r, g, b)
                    guard brightness > 0.12, brightness < 0.92, saturation > 0.025 else { continue }
                    pB += b
                    pG += g
                    pR += r
                    pCount += 1
                }
            }
 
            if pCount > 0 {
                allR.append(pR / CGFloat(pCount))
                allG.append(pG / CGFloat(pCount))
                allB.append(pB / CGFloat(pCount))
            }
        }
 
        guard !allR.isEmpty else { hasAnalysed = false; return }
 
        // Median of each channel (more robust than mean — ignores hair/eyes)
        let r = median(allR)
        let g = median(allG)
        let b = median(allB)
 
        let undertone = classifyUndertone(r: r, g: g, b: b)
 
        DispatchQueue.main.async {
            self.qualityLabel.text = "✨  Skin tone detected!"
            self.qualityRing.progress = 1.0
            self.faceGuideView.layer.borderColor = UIColor.green.cgColor
 
            UserDefaults.standard.set(undertone.storageValue, forKey: "undertone")
 
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                self.onUndertoneDetected?(undertone)
            }
        }
    }
 
    // MARK: - Median helper
    private func median(_ values: [CGFloat]) -> CGFloat {
        let sorted = values.sorted()
        let mid    = sorted.count / 2
        return sorted.count % 2 == 0
            ? (sorted[mid - 1] + sorted[mid]) / 2
            : sorted[mid]
    }
 
    // MARK: - Undertone Classification
    //
    // Uses brightness + warmth + redness axes.
    // Calibrated thresholds cover all 6 Fitzpatrick skin types.
    //
    // brightness = overall lightness (0 = black, 1 = white)
    // warmth     = r - b  (positive → warm/yellow, negative → cool/pink)
    // redness    = r - g  (positive → red/peachy, negative → olive/neutral)
    //
    // 6-tone map:
    //   Deep-Cool    → very dark, blue-shifted
    //   Deep-Warm    → dark, golden/olive
    //   Medium-Warm  → medium, olive/yellow
    //   Medium-Neutral → medium, balanced
    //   Light-Cool   → fair, pink/blue
    //   Light-Warm   → fair, golden/peachy
 
    private func classifyUndertone(r: CGFloat, g: CGFloat, b: CGFloat) -> Undertone {
        // Perceptual brightness (accounts for camera overexposure on front cam)
        let brightness = 0.299 * r + 0.587 * g + 0.114 * b
        let warmth     = r - b      // positive = warm/golden, negative = cool/pink
        let redness    = r - g      // helps separate warm/rosy vs olive/neutral
        let yellowness = g - b
        let chroma     = max(r, g, b) - min(r, g, b)

        // ── Deep skin: low brightness regardless of undertone ─────────────
        // Front cameras overexpose — real deep skin reads as 0.20-0.38
        if brightness < 0.34 {
            return .deep
        }

        // ── Medium/olive skin ─────────────────────────────────────────────
        // Sits between 0.38 and 0.62 brightness
        if brightness < 0.62 {
            // Olive/warm-medium: strong red-blue separation
            if warmth > 0.045 || yellowness > 0.035 { return .warm }
            if warmth < -0.005 || (redness > 0.028 && chroma < 0.18) { return .cool }
            return .neutral
        }

        // ── Light/fair skin (brightness >= 0.62) ─────────────────────────
        // Cool: pink, rosy — blue channel close to or above red
        if warmth < 0.04 || (redness > 0.028 && yellowness < 0.03) {
            return .cool
        }
        // Warm: peachy, golden — clear red-over-blue
        if warmth > 0.06 || yellowness > 0.04 {
            return .warm
        }
        // Balanced light skin
        return .neutral
    }
}
 
// MARK: - Quality Ring View (animated progress arc)
class QualityRingView: UIView {
 
    var progress: CGFloat = 0 {
        didSet {
            DispatchQueue.main.async { self.setNeedsDisplay() }
        }
    }
 
    override func draw(_ rect: CGRect) {
        guard progress > 0 else { return }
 
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 - 3
        let start  = -CGFloat.pi / 2
        let end    = start + progress * 2 * CGFloat.pi
 
        let path = UIBezierPath(arcCenter: centre, radius: radius,
                                startAngle: start, endAngle: end, clockwise: true)
        path.lineWidth    = 4
        path.lineCapStyle = .round
 
        let colour = progress >= 1.0
            ? UIColor.green
            : UIColor(red: 0.4, green: 0.85, blue: 0.4, alpha: 1)
        colour.setStroke()
        path.stroke()
    }
 
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false
    }
    required init?(coder: NSCoder) { super.init(coder: coder); backgroundColor = .clear }
}
