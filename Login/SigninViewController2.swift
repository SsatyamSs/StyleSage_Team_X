import UIKit
import FirebaseAuth
class SigninViewController2: UIViewController {
    
    @IBOutlet weak var emailTextField: UITextField!
    
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var signInButton: UIButton!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        emailTextField.delegate = self
        passwordTextField.delegate = self
        setupUI()
        
       
        signInButton.disableStyle()
        
        setupTextFieldListeners()
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    
    func setupUI() {
        
        // Email
        emailTextField.layer.cornerRadius = 20
        emailTextField.attributedPlaceholder = NSAttributedString(string: "Email")
        emailTextField.setLeftPadding(12)
        
        // Password
        passwordTextField.layer.cornerRadius = 20
        passwordTextField.isSecureTextEntry = true
        passwordTextField.attributedPlaceholder = NSAttributedString(string: "Password")
        passwordTextField.setLeftPadding(12)
        
        // Eye button
        let eyeButton = UIButton(type: .system)

        eyeButton.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        eyeButton.tintColor = UIColor.black.withAlphaComponent(0.7)

        eyeButton.frame = CGRect(x: 0, y: 0, width: 30, height: 30)

        eyeButton.addTarget(self, action: #selector(togglePassword(_:)), for: .touchUpInside)

        passwordTextField.rightView = eyeButton
        passwordTextField.rightViewMode = .always
        
        // Button UI
        signInButton.layer.cornerRadius = 30
        signInButton.setTitle("Sign In", for: .normal)
    }
    
    func setupTextFieldListeners() {
        emailTextField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        passwordTextField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
    }
    
    @objc func textChanged() {
        if isValidLogin() {
            signInButton.enableStyle()
        } else {
            signInButton.disableStyle()
        }
    }
    
    // MARK: - LIVE VALIDATION
    func isValidLogin() -> Bool {
        let email = emailTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        
        return !email.isEmpty &&
        !password.isEmpty &&
        password.count >= 8 &&
        isValidEmail(email)
    }
    
    // MARK: - PASSWORD TOGGLE
    @objc func togglePassword(_ sender: UIButton) {
        
        passwordTextField.isSecureTextEntry.toggle()
        
        let imageName = passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"
        
        sender.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @IBAction func signInTapped(_ sender: UIButton) {
        guard let email    = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty
        else {
            showSignInAlert("Please enter your email and password")
            return
        }

        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.showSignInAlert(error.localizedDescription)
                    return
                }
                // ✅ ADD THESE 3 LINES
                       if let name = result?.user.displayName, !name.isEmpty {
                           UserDefaults.standard.set(name, forKey: "username")
                       }
                self?.goToMainApp()
            }
        }
    }

    func goToMainApp() {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let vc = sb.instantiateViewController(withIdentifier: "MainTabBarController")
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    func showSignInAlert(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    
    func isValidEmail(_ email: String) -> Bool {
            let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
            return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
        }
        
        // MARK: - ALERT
        func showAlert(_ message: String) {
            let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }

extension UITextField {
    
    func setLeftPadding(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
}

extension SigninViewController2: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        
        if textField == emailTextField {
            passwordTextField.becomeFirstResponder() // next field
        } else {
            textField.resignFirstResponder() // keyboard down
        }
        
        return true
    }
}
