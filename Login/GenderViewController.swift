//
//  GenderSelectingViewController.swift
//  Login
//
//  Created by geu on 19/03/26.
//

import UIKit

class GenderViewController: UIViewController {
    
    var selectedGender: String?
    
    @IBOutlet weak var maleButton: UIButton!
    @IBOutlet weak var femaleButton: UIButton!
    @IBOutlet weak var preferNotToSayButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupButtons()
        disableContinueButton()
    }
    
    
    func setupButtons() {
        let buttons = [maleButton, femaleButton, preferNotToSayButton]
        
        buttons.forEach {
            $0?.addPressAnimation()
            $0?.applyGlassEffect()
            $0?.applyUnselectedStyle()
        }
    }
    
    @IBAction func genderTapped(_ sender: UIButton) {
          
          let buttons = [maleButton, femaleButton, preferNotToSayButton]
          
          // reset all
          buttons.forEach { $0?.applyUnselectedStyle() }
          
          // highlight selected
          sender.applySelectedStyle()
          
          // store
          if sender == maleButton {
              selectedGender = "Male"
          } else if sender == femaleButton {
              selectedGender = "Female"
          } else {
              selectedGender = "Prefer not to say"
          }
          
          // enable button
          enableContinueButton()
      }
    
    @IBAction func continueTapped(_ sender: UIButton) {
        guard selectedGender != nil else {
            showAlert("Please select your gender")
            return
        }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "NextViewController")
        
        navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    func disableContinueButton() {
        continueButton.isEnabled = false
        
        // remove glass
        continueButton.subviews.forEach {
            if $0 is UIVisualEffectView {
                $0.removeFromSuperview()
            }
        }
        
        continueButton.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        continueButton.setTitleColor(UIColor.white.withAlphaComponent(0.4), for: .normal)
        
        continueButton.layer.borderWidth = 1
        continueButton.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
    }

    func enableContinueButton() {
        continueButton.isEnabled = true
        continueButton.backgroundColor = .clear
        
        DispatchQueue.main.async {
            self.continueButton.applyGlassEffect()
        }
    }
    
    func showAlert(_ message: String) {
           let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
}
