import UIKit
import FirebaseAuth
import AuthenticationServices
class SigninViewController: UIViewController {

    @IBOutlet weak var signupLabel: UILabel!
    @IBOutlet weak var emailSignInButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupSignupLabel()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        DispatchQueue.main.async{
            
            self.emailSignInButton.applyGlassEffect()
        }
    }

    func setupSignupLabel() {
        
        let text = "Don't have an account? Sign up"
        
        let attributed = NSMutableAttributedString(string: text)

        let range = (text as NSString).range(of: "Sign up")

        // underline + color
        attributed.addAttribute(.underlineStyle,
                                value: NSUnderlineStyle.single.rawValue,
                                range: range)

        attributed.addAttribute(.foregroundColor,
                                value: UIColor.systemPurple,
                                range: range)

        signupLabel.attributedText = attributed
        
        signupLabel.isUserInteractionEnabled = true

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleSignupTap))
        signupLabel.addGestureRecognizer(tap)
    }
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @objc func handleSignupTap(_ gesture: UITapGestureRecognizer) {

        guard let text = signupLabel.attributedText?.string else { return }

        let range = (text as NSString).range(of: "Sign up")

        if gesture.didTapAttributedTextInLabel(label: signupLabel, inRange: range) {

            print("Signup tapped")

            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "SignupViewController")

            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func emailSignInTapped(_ sender: UIButton) {
//        let storyboard = UIStoryboard(name: "Main", bundle: nil)
//            
//            let vc = storyboard.instantiateViewController(withIdentifier: "SigninViewController2") as! SigninViewController2
//            
//            navigationController?.pushViewController(vc, animated: true)
        
        print("Button tapped ")
            
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "SigninViewController2") as! SigninViewController2
            
            navigationController?.pushViewController(vc, animated: true)
    }
    // Connect this to your 'Sign in with Apple' button in Storyboard
    @IBAction func signInWithAppleTapped(_ sender: UIButton) {
        let provider = ASAuthorizationAppleIDProvider()
        let request  = provider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }

    // Called after any successful login
    func goToMainApp() {
        DispatchQueue.main.async {
            let sb = UIStoryboard(name: "Main", bundle: nil)
            let vc = sb.instantiateViewController(withIdentifier: "MainTabBarController")
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true)
        }
    }
    
}

extension UITapGestureRecognizer {

    func didTapAttributedTextInLabel(label: UILabel, inRange targetRange: NSRange) -> Bool {

        guard let attributedText = label.attributedText else { return false }

        let textStorage = NSTextStorage(attributedString: attributedText)
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: CGSize.zero)

        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        textContainer.lineFragmentPadding = 0
        textContainer.lineBreakMode = label.lineBreakMode
        textContainer.maximumNumberOfLines = label.numberOfLines
        textContainer.size = label.bounds.size

        let location = self.location(in: label)

        let textBoundingBox = layoutManager.usedRect(for: textContainer)

        let offset = CGPoint(
            x: (label.bounds.size.width - textBoundingBox.size.width) * 0.5 - textBoundingBox.origin.x,
            y: (label.bounds.size.height - textBoundingBox.size.height) * 0.5 - textBoundingBox.origin.y
        )

        let locationInText = CGPoint(
            x: location.x - offset.x,
            y: location.y - offset.y
        )

        let index = layoutManager.characterIndex(
            for: locationInText,
            in: textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )

        return NSLocationInRange(index, targetRange)
    }
}
extension SigninViewController: ASAuthorizationControllerDelegate,
                                ASAuthorizationControllerPresentationContextProviding {

    func presentationAnchor(
        for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return view.window!
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization) {

        guard let credential = authorization.credential
                as? ASAuthorizationAppleIDCredential,
              let tokenData   = credential.identityToken,
              let tokenString = String(data: tokenData, encoding: .utf8)
        else { return }

            let firebaseCredential = OAuthProvider.appleCredential(
                withIDToken: tokenString,
                rawNonce: nil,
                fullName: credential.fullName)

        Auth.auth().signIn(with: firebaseCredential) { [weak self] result, error in
            if let error = error {
                print("Apple sign in error: \(error)")
                return
            }
            // ✅ ADD THESE 3 LINES
                if let name = result?.user.displayName, !name.isEmpty {
                    UserDefaults.standard.set(name, forKey: "username")
                }
            self?.goToMainApp()
        }
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error) {
        print("Apple Sign In failed: \(error)")
    }
}
