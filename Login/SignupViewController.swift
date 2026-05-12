import UIKit
import FirebaseAuth
class SignupViewController: UIViewController , UITextFieldDelegate {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var termsLabel: UILabel!
    
    // ── Inline error labels (create programmatically below each field) ──
        // In storyboard: add a UILabel directly below each text field,
        // set font size 12, colour red, hidden = true, tag = 101/102/103/104
        // OR let this file create them automatically (see createErrorLabel)
        private var usernameError:        UILabel!
        private var emailError:           UILabel!
        private var passwordError:        UILabel!
        private var confirmPasswordError: UILabel!
     
        // MARK: - Lifecycle
        override func viewDidLoad() {
            super.viewDidLoad()
     
            let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            view.addGestureRecognizer(tap)
     
            setupTermsLabel()
            setupPasswordToggle()
            setupErrorLabels()
            setupTextFieldListeners()
     
            continueButton.disableStyle()
     
            passwordTextField.textContentType        = .oneTimeCode
            confirmPasswordTextField.textContentType = .oneTimeCode
     
            usernameTextField.delegate        = self
            emailTextField.delegate           = self
            passwordTextField.delegate        = self
            confirmPasswordTextField.delegate = self
        }
     
        // MARK: - Error labels (injected below each field)
        private func setupErrorLabels() {
            usernameError        = makeErrorLabel(below: usernameTextField)
            emailError           = makeErrorLabel(below: emailTextField)
            passwordError        = makeErrorLabel(below: passwordTextField)
            confirmPasswordError = makeErrorLabel(below: confirmPasswordTextField)
        }
     
        private func makeErrorLabel(below field: UITextField) -> UILabel {
            let label = UILabel()
            label.font          = UIFont.systemFont(ofSize: 12, weight: .medium)
            label.textColor     = UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1)
            label.numberOfLines = 0
            label.isHidden      = true
            label.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(label)
     
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: field.bottomAnchor, constant: 4),
                label.leadingAnchor.constraint(equalTo: field.leadingAnchor),
                label.trailingAnchor.constraint(equalTo: field.trailingAnchor),
            ])
            return label
        }
     
        // Show error on a specific field
        private func showFieldError(_ label: UILabel, on field: UITextField, message: String) {
            label.text      = message
            label.isHidden  = false
            // Red border on the field
            field.layer.borderColor = UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1).cgColor
            field.layer.borderWidth = 1.5
            field.layer.cornerRadius = field.layer.cornerRadius > 0 ? field.layer.cornerRadius : 10
     
            // Shake animation
            let shake       = CAKeyframeAnimation(keyPath: "transform.translation.x")
            shake.values    = [0, -8, 8, -6, 6, -4, 4, 0]
            shake.duration  = 0.4
            field.layer.add(shake, forKey: "shake")
        }
     
        // Clear error on a specific field
        private func clearFieldError(_ label: UILabel, on field: UITextField) {
            label.isHidden      = true
            field.layer.borderWidth = 0
        }
     
        // Clear all errors
        private func clearAllErrors() {
            clearFieldError(usernameError,        on: usernameTextField)
            clearFieldError(emailError,           on: emailTextField)
            clearFieldError(passwordError,        on: passwordTextField)
            clearFieldError(confirmPasswordError, on: confirmPasswordTextField)
        }
     
        // MARK: - Keyboard
        @objc func dismissKeyboard() { view.endEditing(true) }
     
        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            if      textField == usernameTextField        { emailTextField.becomeFirstResponder() }
            else if textField == emailTextField           { passwordTextField.becomeFirstResponder() }
            else if textField == passwordTextField        { confirmPasswordTextField.becomeFirstResponder() }
            else                                         { textField.resignFirstResponder() }
            return true
        }
     
        // Clear field error as soon as user starts typing again
        func textFieldDidBeginEditing(_ textField: UITextField) {
            switch textField {
            case usernameTextField:        clearFieldError(usernameError,        on: usernameTextField)
            case emailTextField:           clearFieldError(emailError,           on: emailTextField)
            case passwordTextField:        clearFieldError(passwordError,        on: passwordTextField)
            case confirmPasswordTextField: clearFieldError(confirmPasswordError, on: confirmPasswordTextField)
            default: break
            }
        }
     
        // MARK: - Live validation (enable/disable button)
        func setupTextFieldListeners() {
            [usernameTextField, emailTextField, passwordTextField, confirmPasswordTextField].forEach {
                $0?.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
            }
        }
     
        @objc func textDidChange() {
            let allFilled = !(usernameTextField.text ?? "").isEmpty &&
                            !(emailTextField.text ?? "").isEmpty &&
                            !(passwordTextField.text ?? "").isEmpty &&
                            !(confirmPasswordTextField.text ?? "").isEmpty
            if allFilled { continueButton.enableStyle() } else { continueButton.disableStyle() }
        }
     
        // MARK: - Full validation with inline errors
        // Returns true only if every field passes. Shows inline error on first failing field.
        func validateFields() -> Bool {
            clearAllErrors()
     
            let username        = usernameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let email           = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let password        = passwordTextField.text ?? ""
            let confirmPassword = confirmPasswordTextField.text ?? ""
     
            // Username
            if username.isEmpty {
                showFieldError(usernameError, on: usernameTextField, message: "Username cannot be empty")
                return false
            }
            if username.count < 3 {
                showFieldError(usernameError, on: usernameTextField, message: "Username must be at least 3 characters")
                return false
            }
            if username.count > 30 {
                showFieldError(usernameError, on: usernameTextField, message: "Username must be under 30 characters")
                return false
            }
     
            // Email
            if email.isEmpty {
                showFieldError(emailError, on: emailTextField, message: "Email cannot be empty")
                return false
            }
            if !isValidEmail(email) {
                showFieldError(emailError, on: emailTextField, message: "Enter a valid email — e.g. name@example.com")
                return false
            }
     
            // Password
            if password.isEmpty {
                showFieldError(passwordError, on: passwordTextField, message: "Password cannot be empty")
                return false
            }
            if password.count < 8 {
                showFieldError(passwordError, on: passwordTextField, message: "Password must be at least 8 characters")
                return false
            }
            if !password.contains(where: { $0.isNumber }) {
                showFieldError(passwordError, on: passwordTextField, message: "Password must include at least one number")
                return false
            }
     
            // Confirm password
            if confirmPassword.isEmpty {
                showFieldError(confirmPasswordError, on: confirmPasswordTextField, message: "Please confirm your password")
                return false
            }
            if password != confirmPassword {
                showFieldError(confirmPasswordError, on: confirmPasswordTextField, message: "Passwords do not match")
                return false
            }
     
            return true
        }
     
        // MARK: - Continue tapped
        @IBAction func continueTapped(_ sender: UIButton) {
            guard validateFields() else { return }
     
            let email    = emailTextField.text!.trimmingCharacters(in: .whitespaces)
            let password = passwordTextField.text!
            let username = usernameTextField.text!.trimmingCharacters(in: .whitespaces)
     
            continueButton.isEnabled = false
     
            Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    self.continueButton.isEnabled = true
     
                    if let error = error {
                        let nsErr  = error as NSError
                        let domain = nsErr.domain
                        let code   = nsErr.code
     
                        if domain == AuthErrorDomain {
                            if code == AuthErrorCode.emailAlreadyInUse.rawValue {
                                // Show inline error on email field + offer sign in
                                self.showFieldError(self.emailError, on: self.emailTextField,
                                                   message: "This email is already registered")
                                let alert = UIAlertController(
                                    title: "Email Already Registered",
                                    message: "An account with this email already exists. Would you like to sign in instead?",
                                    preferredStyle: .alert)
                                alert.addAction(UIAlertAction(title: "Sign In", style: .default) { _ in
                                    self.navigationController?.popViewController(animated: true)
                                })
                                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                                self.present(alert, animated: true)
     
                            } else if code == AuthErrorCode.invalidEmail.rawValue {
                                self.showFieldError(self.emailError, on: self.emailTextField,
                                                   message: "This email address is not valid")
     
                            } else if code == AuthErrorCode.weakPassword.rawValue {
                                self.showFieldError(self.passwordError, on: self.passwordTextField,
                                                   message: "Password is too weak — try adding numbers or symbols")
     
                            } else if code == AuthErrorCode.networkError.rawValue {
                                self.showAlert(title: "No Connection",
                                              message: "Check your internet connection and try again.")
                            } else {
                                self.showAlert(title: "Sign Up Failed",
                                              message: error.localizedDescription)
                            }
                        } else {
                            self.showAlert(title: "Sign Up Failed", message: error.localizedDescription)
                        }
                        return
                    }
     
                    // ✅ Success — save display name and go to onboarding
                    let changeRequest = result?.user.createProfileChangeRequest()
                    changeRequest?.displayName = username
                    changeRequest?.commitChanges(completion: nil)
                    UserDefaults.standard.set(username, forKey: "username")

                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyboard.instantiateViewController(
                        withIdentifier: "GenderViewController") as! GenderViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
        }
     
        // MARK: - Helpers
     
        func isValidEmail(_ email: String) -> Bool {
            let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
            return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
        }
     
        func showAlert(title: String, message: String) {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
     
        // MARK: - Password toggle
        func setupPasswordToggle() {
            passwordTextField.isSecureTextEntry        = true
            confirmPasswordTextField.isSecureTextEntry = true
     
            let eye1 = UIButton(type: .system)
            eye1.setImage(UIImage(systemName: "eye.slash"), for: .normal)
            eye1.addTarget(self, action: #selector(togglePassword), for: .touchUpInside)
            eye1.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
            passwordTextField.rightView     = eye1
            passwordTextField.rightViewMode = .always
     
            let eye2 = UIButton(type: .system)
            eye2.setImage(UIImage(systemName: "eye.slash"), for: .normal)
            eye2.addTarget(self, action: #selector(toggleConfirmPassword), for: .touchUpInside)
            eye2.frame = CGRect(x: 0, y: 0, width: 30, height: 30)
            confirmPasswordTextField.rightView     = eye2
            confirmPasswordTextField.rightViewMode = .always
        }
     
        @objc func togglePassword(_ sender: UIButton) {
            passwordTextField.isSecureTextEntry.toggle()
            sender.setImage(UIImage(systemName: passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"), for: .normal)
        }
     
        @objc func toggleConfirmPassword(_ sender: UIButton) {
            confirmPasswordTextField.isSecureTextEntry.toggle()
            sender.setImage(UIImage(systemName: confirmPasswordTextField.isSecureTextEntry ? "eye.slash" : "eye"), for: .normal)
        }
     
        // MARK: - Terms label
        func setupTermsLabel() {
            let text = "By signing up to Style Sage you are agreeing to our Terms and Conditions and for your personal data to be processed in accordance with our Privacy Policy"
            let attributed = NSMutableAttributedString(string: text)
     
            let termsRange   = (text as NSString).range(of: "Terms and Conditions")
            let privacyRange = (text as NSString).range(of: "Privacy Policy")
     
            for range in [termsRange, privacyRange] {
                attributed.addAttribute(.foregroundColor, value: UIColor.systemPurple, range: range)
                attributed.addAttribute(.underlineStyle,  value: NSUnderlineStyle.single.rawValue, range: range)
            }
            termsLabel.attributedText = attributed
        }
    }
