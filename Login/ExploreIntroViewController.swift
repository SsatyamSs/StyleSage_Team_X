//
//  ExploreIntroViewController.swift
//  Login
//
//  Created by geu on 09/03/26.
//

import UIKit

class ExploreIntroViewController: UIViewController {
    @IBOutlet weak var continueButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        DispatchQueue.main.async{
            
            self.continueButton.applyGlassEffect()
        }
    }
    
    @IBAction func continueTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "ChooseExploreViewController")

                navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
}
