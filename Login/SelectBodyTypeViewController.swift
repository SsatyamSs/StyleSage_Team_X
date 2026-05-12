//
//  SelectBodyTypeViewController.swift
//  Login
//
//  Created by Pranjal Raturi on 20/03/26.
//

import UIKit

class SelectBodyTypeViewController: UIViewController {
    
    var selectedBodyType: String?
    
    @IBOutlet weak var rectangleView: UIView!
    @IBOutlet weak var triangleView: UIView!
    @IBOutlet weak var hourglassView: UIView!
    @IBOutlet weak var invertedView: UIView!
    @IBOutlet weak var ovalView: UIView!
    @IBOutlet weak var diamondView: UIView!
    
    @IBOutlet weak var continueButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        disableContinueButton()
        setupTapGestures()
    }
    
    // ❌ IMPORTANT: viewDidLayoutSubviews NOT NEEDED NOW
    // remove it completely
    
    // MARK: - Tap Setup
    func setupTapGestures() {
        addTap(to: rectangleView, type: "Rectangle")
        addTap(to: triangleView, type: "Triangle")
        addTap(to: hourglassView, type: "Hourglass")
        addTap(to: invertedView, type: "Inverted")
        addTap(to: ovalView, type: "Oval")
        addTap(to: diamondView, type: "Diamond")
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    func addTap(to view: UIView, type: String) {
        let tap = UITapGestureRecognizer(target: self, action: #selector(cardTapped(_:)))
        view.addGestureRecognizer(tap)
        view.tag = type.hashValue
        view.isUserInteractionEnabled = true
        
        // default styling
        view.layer.cornerRadius = 20
        view.layer.borderWidth = 0
    }
    
    @objc func cardTapped(_ sender: UITapGestureRecognizer) {
        
        guard let tappedView = sender.view else { return }
        
        // reset all
        resetAllCards()
        
        // highlight selected
        applySelectedStyle(to: tappedView)
        
        // save selection
        selectedBodyType = getType(from: tappedView.tag)
        
        // enable button
        enableContinueButton()
    }
    
    // MARK: - Reset
    func resetAllCards() {
        let allViews = [rectangleView, triangleView, hourglassView, invertedView, ovalView, diamondView]
        
        allViews.forEach {
            $0?.layer.borderWidth = 0
        }
    }
    
    func applySelectedStyle(to view: UIView) {
            view.layer.borderWidth = 2
            view.layer.borderColor = UIColor.white.cgColor
            view.layer.cornerRadius = 20
        }
        
        // MARK: - Get Type
        func getType(from tag: Int) -> String {
            switch tag {
            case rectangleView.tag: return "Rectangle"
            case triangleView.tag: return "Triangle"
            case hourglassView.tag: return "Hourglass"
            case invertedView.tag: return "Inverted"
            case ovalView.tag: return "Oval"
            case diamondView.tag: return "Diamond"
            default: return ""
            }
        }

        // MARK: - Disable Button
    func disableContinueButton() {
        continueButton.isEnabled = false
        
        // remove blur if any
        continueButton.subviews.forEach {
            if $0 is UIVisualEffectView {
                $0.removeFromSuperview()
            }
        }
        
        continueButton.backgroundColor = UIColor.white.withAlphaComponent(0.12)
                continueButton.setTitleColor(UIColor.white.withAlphaComponent(0.4), for: .normal)
                
                continueButton.layer.cornerRadius = 25
                continueButton.layer.borderWidth = 1
                continueButton.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
            }

            // MARK: - Enable Button
            func enableContinueButton() {
                continueButton.isEnabled = true
                
                continueButton.backgroundColor = .clear
                
                // apply glass effect once
                DispatchQueue.main.async {
                    self.continueButton.applyGlassEffect()
                }
            }
    
    @IBAction func continueTapped(_ sender: UIButton) {
        
        guard selectedBodyType != nil else { return }
        
        // OPTIONAL: save selection
        UserDefaults.standard.set(selectedBodyType, forKey: "bodyType")
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let tabBarVC = storyboard.instantiateViewController(withIdentifier: "MainTabBarController")
        
        // Switch root (FULL SCREEN TRANSITION)
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            
            UIView.transition(with: sceneDelegate.window!,
                              duration: 0.3,
                              options: .transitionCrossDissolve,
                              animations: {
                sceneDelegate.window?.rootViewController = tabBarVC
            })
        }
    }
    
    
    
    
        }
