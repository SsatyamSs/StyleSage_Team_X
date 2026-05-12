

import UIKit
import AVFoundation

class ChooseExploreViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    @IBOutlet weak var scanCamera: UIButton!
    @IBOutlet weak var exploreManually: UIButton!
    
    override func viewDidLoad() {
            super.viewDidLoad()
        }
     
        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            DispatchQueue.main.async {
                self.scanCamera?.applyGlassEffect()
                self.exploreManually?.applyGlassEffect()
            }
        }
     
        // MARK: - Camera Path (AI Detection)
     
        @IBAction func scanCameraTapped(_ sender: UIButton) {
            checkCameraPermission()
        }
     
        private func checkCameraPermission() {
            switch AVCaptureDevice.authorizationStatus(for: .video) {
     
            case .authorized:
                openSkinToneCamera()
     
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    DispatchQueue.main.async {
                        if granted {
                            self.openSkinToneCamera()
                        }
                    }
                }
     
            case .denied, .restricted:
                showCameraAlert()
     
            default:
                break
            }
        }
     
        private func openSkinToneCamera() {
            let cameraVC = SkinToneCameraViewController()
     
            // When AI detects the undertone → go straight to ResultViewController
            cameraVC.onUndertoneDetected = { [weak self] undertone in
                guard let self = self else { return }
     
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let resultVC = storyboard.instantiateViewController(
                    withIdentifier: "ResultViewController"
                ) as! ResultViewController
     
                resultVC.undertone = undertone
     
                // Replace the camera screen with result (so back button doesn't go back to camera)
                var stack = self.navigationController?.viewControllers ?? []
                stack.removeLast()           // remove camera VC
                stack.append(resultVC)
                self.navigationController?.setViewControllers(stack, animated: true)
            }
     
            navigationController?.pushViewController(cameraVC, animated: true)
        }
     
        // MARK: - Manual Path
     
        @IBAction func exploreManuallyTapped(_ sender: UIButton) {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "UndertoneViewController")
            navigationController?.pushViewController(vc, animated: true)
        }
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
     
        // MARK: - Camera Permission Alert
     
        private func showCameraAlert() {
            let alert = UIAlertController(
                title: "Camera Access Needed",
                message: "Please enable camera access in Settings to detect your skin tone.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            alert.addAction(UIAlertAction(title: "Open Settings", style: .default) { _ in
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            })
            present(alert, animated: true)
        }
    }
