//
//  HomeController.swift
//  CD-BANK
//
//  Created by mamatha YN on 12/03/21.
//

import UIKit

import TridentitySDK

class HomeController: UIViewController {
    @IBOutlet weak var registerdCustomerIdLbl: UILabel!
    @IBOutlet weak var registerdNumberLbl: UILabel!
    @IBOutlet weak var customerIdTextField: UITextField!
    @IBOutlet weak var mobileNumberTextField: UITextField!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var mirroringSwitch: UISwitch!
    var tapGestureRecognizer: UITapGestureRecognizer?
    lazy private var loadingIndicator = LoadingOverlay()
    @IBOutlet weak var offlineOtpButton: UIButton!
    @IBOutlet weak var appNavigationSwitch: UISwitch!
    @IBOutlet weak var themeTextView: UITextView!
    @IBOutlet weak var cifTextField: UITextField!
    private var activeTextInput: UIView?

    var scrCtrl: ScreenCtrl? {
        var rec: AppCtrl?
        if Thread.isMainThread {
            rec = (UIApplication.shared.delegate as! AppDelegate).appCtrl
        }else {
        DispatchQueue.main.sync {
            rec = (UIApplication.shared.delegate as! AppDelegate).appCtrl
        }
        }
        return rec?.screenCtrl
   }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        themeTextView.delegate = self
        mobileNumberTextField.delegate = self
        cifTextField.delegate = self
        customerIdTextField.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        scrollView.keyboardDismissMode = .onDrag
        scrCtrl?.setRightLogo(navigationItem)
        //reset as false, client is responsible to call validate token api whenever need
        UserDefaults.standard.set(false, forKey: "isTokenValidate")
        UserDefaults.standard.synchronize()
        mobileNumberTextField.placeholder = "910000000000"
        mobileNumberTextField.text = UserDefaults.standard.value(forKey: "mobileNumber") as? String ?? ""
        cifTextField.text = UserDefaults.standard.value(forKey: "cif") as? String ?? ""
        tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGestureRecognizer ?? UITapGestureRecognizer())
        setupNavigation()

    }

    private func setupNavigation() {
        let tintColor = UIColor.color(withHexString: "#FFFFFF")
        let  navBackgroundColor = UIColor.color(withHexString: "#591234")
        self.navigationController?.setBackgroundColor(navBackgroundColor, tintColor: tintColor)
    }

    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let themeConfig: Any = getThemeModel() ?? getDictionaryFromTextView()
        let enviromentSettings = EnviromentSettings()
        enviromentSettings.updateSelectedClientName()
        let clientConfig = enviromentSettings.getEnvAndClientId()
        
        let json = ["themeConfig": nil, "environment": clientConfig.0, "clientId": clientConfig.1] as [String : Any]

        TridentitySDKInterface.shared.configureSDK(jsonObject: json, completionHandler:  { (status, data) in
            self.showAlert(dict: data)
        })
        //configureTheme()

        let userDefault = UserDefaults.standard
        mirroringSwitch.isOn = userDefault.bool(forKey: "mirroringByPassEnabled")
        appNavigationSwitch.isOn = userDefault.bool(forKey: "TDYEnableAppNavigation")
        if !self.isMovingToParent {
            self.navigationController?.setNavigationBarHidden(false, animated: false)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @IBAction func configureSDK(sender: UIButton) {
        let enviromentSettings = EnviromentSettings()
        let clientConfig = enviromentSettings.getEnvAndClientId()
        let themeConfig: Any = getThemeModel() ?? getDictionaryFromTextView()
        let json = ["themeConfig": nil, "environment": clientConfig.0, "clientId": clientConfig.1] as [String : Any]
        TridentitySDKInterface.shared.configureSDK(jsonObject: json, completionHandler:  { (status, data) in
            self.showAlert(dict: data)
        })
    }
    
    @IBAction func configureClientEnvironment(sender: UIButton) {
        let settingViewController = TDYLocalSettingsViewController.load(from: .parentClientAppStoryBoard)
        if self.navigationController?.viewControllers.count ?? 0 < 1 {
            settingViewController.modalPresentationStyle = .fullScreen
            self.present(settingViewController, animated: true)
        } else {
            self.navigationController?.pushViewController(settingViewController, animated: true)
        }
    }
    
    func getThemeModel() -> ThemeModel? {
        guard let text = themeTextView.text, !text.isEmpty else {
            print("Text view is empty")
            return nil
        }
        guard let data = text.data(using: .utf8) else {
            print("Could not convert text to data")
            return nil
        }
        
        do {
            let toolbarCustomization = ToolbarThemeCustomization(textColor: "#FFFFFF", backgroundColor: "#FF5C34")
            let primaryButtonCustomization = PrimaryCustomButtonCustomization(enabledBackgroundColor: "#FF5C34",
                                                                              enabledTextColor: "#FFFFFF",
                                                                              disabledBackgroundColor: "#000000",
                                                                              disabledTextColor: "#FFFFFF")
            let secondaryButtonCustomization = SecondaryCustomButtonCustomization(enabledBackgroundColor: "#FF5C34",
                                                                                  enabledTextColor: "#FFFFFF",
                                                                                  disabledBackgroundColor: "#964B00",
                                                                                  disabledTextColor: "#ff0000")
            let buttonCustomization = ButtonCustomization(primaryButtonCustomization: primaryButtonCustomization,
                                                          secondaryButtonCustomization: secondaryButtonCustomization)
            let uICustomization = UICustomization(buttonCustomization: buttonCustomization,
                                                  toolbarCustomization: toolbarCustomization)
            let themeModel = ThemeModel(uiCustomization: uICustomization)
            //            let themeModel = try JSONDecoder().decode(ThemeModel.self, from: data)
            print(themeModel)
            return themeModel
        } catch {
            print(error.localizedDescription)
        }
        return nil
    }
    
    func getDictionaryFromTextView() -> [String: Any]? {
        guard let text = themeTextView.text, !text.isEmpty else {
            print("Text view is empty")
            return nil
        }

        guard let data = text.data(using: .utf8) else {
            print("Could not convert text to data")
            return nil
        }

        do {
            // Parse JSON into dictionary
            if let dictionary = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                return dictionary
            }
        } catch {
            print("Error parsing JSON: \(error)")
        }
        return nil
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @IBAction func initiateSecurePay(_ sender: UIButton!) {
        let client = ClientAppSchemeManager.shared.clientAppName
        switch client {
        default:
            startRegistration()
            break
        }
    }
    
#if SIB
    @IBAction func showOfflineotp(_ sender: UIButton) {
// NOTE: Add public interface with homeViewController to test
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        guard let navigation = self.navigationController,
//        let tokenFcm = appDelegate.fcmToken else {
//            return
//        }
//        TridentitySDKInterface.sharedAuth.tridentSDKDelegate = self
//        TridentitySDKInterface.sharedAuth.showOfflineOtp(withMobileNumber:
//                                                            self.mobileNumberTextField.text ?? "",
//                                                          fcmToken: tokenFcm,
//                                                          presenter: navigation)
    }
    
    @IBAction func showOfflineotpWithOutTabbar(_ sender: UIButton) {
// NOTE: Add public interface with homeViewController to test
//        let appDelegate = UIApplication.shared.delegate as! AppDelegate
//        guard let navigation = self.navigationController,
//        let tokenFcm = appDelegate.fcmToken else {
//            return
//        }
//        TridentitySDKInterface.sharedAuth.tridentSDKDelegate = self
//        TridentitySDKInterface.sharedAuth.showOfflineOtpWithoutTabbar(withMobileNumber:
//                                                                        self.mobileNumberTextField.text ?? "",
//                                                                    fcmToken: tokenFcm,
//                                                                    presenter: navigation)
             
    }
    
    @IBAction func mirroringSwitchValueChanged(_ sender: UISwitch) {
        mirroringSwitch.isOn = sender.isOn
        UserDefaults.standard.setValue(sender.isOn, forKey: "mirroringByPassEnabled")
        UserDefaults.standard.synchronize()
    }
    
    @IBAction func enableAppNavigationSwitchValueChanged(_ sender: UISwitch) {
        appNavigationSwitch.isOn = sender.isOn
        UserDefaults.standard.setValue(sender.isOn, forKey: "TDYEnableAppNavigation")
        UserDefaults.standard.synchronize()
    }

    private func startRegistration() {

        let topViewController: UIViewController = self.navigationController?.topViewController ?? self
        TridentitySDKInterface.shared.tridentSDKDelegate = self
        let json = ["mobileNumber": mobileNumberTextField.text ?? "", "cif": cifTextField.text ?? ""]
        TridentitySDKInterface.shared.initiateRegistration(jsonObject: json,
                                                               presenter: topViewController,
                                                               completionHandler: { status, details in

            print("UI - SDK completion handler ::: \(status) \(String(describing: details))")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.showAlert(dict: details)
            }
        })

    }
    #endif
    
    private func showProgressOverlayView() {
        DispatchQueue.main.async {[weak self] in
            self?.loadingIndicator.show()
        }
    }
        
    private func hideProgressOverlayView() {
        DispatchQueue.main.async {[weak self] in
            self?.loadingIndicator.hide()
        }
    }
}


extension HomeController: TridentSDKDelegate {
    func showCustomerStatus(message: String) {
        DispatchQueue.main.async {
            Toast.showToast(message: message.debugDescription, duration: 1.5)
        }
    }
    
    func fetchStatus(data: [String: Any]) {
        print("fetch status of API = \(data)")
//        DispatchQueue.main.async {
//            Toast.showToast(message: data.debugDescription, duration: 1.5)
//        }
    }
}


extension HomeController {
    private func isRegisteredByNumber(mobileNumber: String?, cif: String?) {
        let json = ["mobileNumber": mobileNumber, "cif": cif]
        
        //"389h62lTLMhg0nC+HHlqNCE7HyO0sdftOSdYHA=="
        TridentitySDKInterface.shared.checkRegistrationStatus(jsonObject: json, completionHandler: { [weak self] isRegistered, otherInfo in
            guard let weakSelf = self else{return}
            DispatchQueue.main.async {
                weakSelf.registerdNumberLbl.text = "\(isRegistered)"
                self?.showAlert(dict: otherInfo)
            }
        })
    }
}

extension HomeController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()

        if textField.tag == 12 {
            UserDefaults.standard.setValue(textField.text?.removeWhitespace(), forKey: "mobileNumber")
            isRegisteredByNumber(mobileNumber: textField.text?.removeWhitespace(), cif: nil)
        } else if textField.tag == 130 {
            UserDefaults.standard.setValue(textField.text?.removeWhitespace(), forKey: "cif")
            isRegisteredByNumber(mobileNumber: nil, cif: textField.text?.removeWhitespace())
        }
        return false
    }
}

extension UIViewController {
    func showAlert(dict: [String : Any]?) {
//        DispatchQueue.main.async {
//            let alertVC = UIAlertController(title: "App CallBack", message: dict?.debugDescription, preferredStyle: .alert)
//            let okAction = UIAlertAction(title: "OK", style: .default)
//            alertVC.addAction(okAction)
//            self.present(alertVC, animated: true)
//        }
    }
}

extension HomeController: UITextViewDelegate {

    func textViewDidBeginEditing(_ textView: UITextView) {
        activeTextInput = textView
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        activeTextInput = nil
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        ensureCaretVisible(textView)
    }

    @objc private func keyboardWillShow(notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

        let keyboardFrameInView = view.convert(keyboardFrame, from: nil)
        let contentInsets = UIEdgeInsets(
            top: 0.0,
            left: 0.0,
            bottom: keyboardFrameInView.height,
            right: 0.0
        )

        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
        if let activeTextView = activeTextInput as? UITextView {
            ensureCaretVisible(activeTextView)
        }
    }

    @objc private func keyboardWillHide(notification: Notification) {
        let contentInsets = UIEdgeInsets.zero
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
    }

    private func ensureCaretVisible(_ textView: UITextView) {
        guard let selectedRange = textView.selectedTextRange else { return }
        var caretRect = textView.caretRect(for: selectedRange.end)
        caretRect.size.height += 8
        caretRect = textView.convert(caretRect, to: scrollView)
        scrollRectToVisible(caretRect)
    }

    private func scrollRectToVisible(_ rect: CGRect) {
        var visibleArea = scrollView.bounds
        visibleArea.size.height -= scrollView.contentInset.bottom
        if !visibleArea.contains(rect) {
            var newScrollOffset = scrollView.contentOffset
            if rect.maxY > visibleArea.maxY {
                newScrollOffset.y = rect.maxY - visibleArea.height + 20
            }
            else if rect.minY < visibleArea.minY {
                newScrollOffset.y = rect.minY - 20
            }
            UIView.animate(withDuration: 0.3) {
                self.scrollView.contentOffset = newScrollOffset
            }
        }
    }
}


