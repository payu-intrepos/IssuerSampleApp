//
//  HeadlessSampleAppViewController.swift
//  CD-BANK
//
//  Created by Sneha on 24/04/24.
//

import UIKit
import TridentityHeadlessSDK
import MessageUI

class HeadlessSampleAppViewController: UIViewController {
    @IBOutlet weak var enableConsentSwitch: UISwitch!
    @IBOutlet weak var enableDeviceBindingSwitch: UISwitch!
    @IBOutlet weak var enableSendSmsFromAppSwitch: UISwitch!
    @IBOutlet weak var mobileNumberTextField: UITextField!
    @IBOutlet weak var txnIdTextField: UITextField!
    @IBOutlet weak var sendSmsFromSDKLabel: UILabel!
    @IBOutlet weak var offlienOtpButton: UIButton!
    @IBOutlet weak var viewPassbookButton: UIButton!
    @IBOutlet weak var getFeaturesButton: UIButton!

    private var composeMessageViewController: MFMessageComposeViewController?
    var enableConsent = false
    var enableDeviceBinding = false
    var enableSendSmsFromApp = true
    var fcmToken = ""
    var number = ""
    var txnId = ""
    var tapGesture = UITapGestureRecognizer()
    var client: Client = .HEADLESS
    var interface = TridentityHeadlessSDKInterface.shared

    private let loadingIndicator: UIActivityIndicatorView = {
        let progress = UIActivityIndicatorView()
        progress.style = .large
        progress.hidesWhenStopped = true
        progress.translatesAutoresizingMaskIntoConstraints = false
        return progress
    }()

    func showLoadingIndicator() {
        DispatchQueue.main.async { [weak self] in
            guard let weakSelf = self else { return }
            if weakSelf.loadingIndicator.isAnimating { return }
            if !(weakSelf.view.subviews.contains(weakSelf.loadingIndicator)) {
                weakSelf.setupUI()
            }
            weakSelf.loadingIndicator.startAnimating()
        }
    }

    func hideLoadingIndicator() {
        DispatchQueue.main.async { [weak self] in
            guard let weakSelf = self else { return }
            if !weakSelf.loadingIndicator.isAnimating { return }
            weakSelf.loadingIndicator.stopAnimating()
            weakSelf.loadingIndicator.removeFromSuperview()
        }
    }

    private func setupUI() {
        view.addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor
                .constraint(equalTo: self.view.centerXAnchor),
            loadingIndicator.centerYAnchor
                .constraint(equalTo: self.view.centerYAnchor),
            loadingIndicator.widthAnchor
                .constraint(equalToConstant: 50),
            loadingIndicator.heightAnchor
                .constraint(equalTo: self.loadingIndicator.widthAnchor)
        ])
    }

    override func viewDidLoad() {
        enableConsentSwitch.isOn = client == .HEADLESS
        enableDeviceBindingSwitch.isOn = client == .HEADLESS
        enableSendSmsFromAppSwitch.isOn = client == .HEADLESS
        enableSendSmsFromAppSwitch.isHidden = !enableDeviceBindingSwitch.isOn
        sendSmsFromSDKLabel.isHidden = !enableDeviceBindingSwitch.isOn

        if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
           let fcmToken = appDelegate.fcmToken {
            self.fcmToken = fcmToken
        }
        tapGesture = UITapGestureRecognizer(target: self, action: #selector(viewTapped(sender:)))
        view.addGestureRecognizer(tapGesture)
    }

    @objc func viewTapped(sender: UITapGestureRecognizer) {
        view.endEditing(true)
    }

    private func sendSms(messageBody: String, number: String) {
        DispatchQueue.main.async {
            if MFMessageComposeViewController.canSendText() {
                self.composeMessageViewController = MFMessageComposeViewController()
                self.composeMessageViewController?.body = messageBody
                self.composeMessageViewController?.recipients = [number]
                self.composeMessageViewController?.messageComposeDelegate = self
                self.composeMessageViewController?.isModalInPresentation = true
                self.hideLoadingIndicator()
                self.present(self.composeMessageViewController!, animated: true, completion: nil)
            }
        }
    }

    func termsAndConditionsFetchd() {
        DispatchQueue.main.async { [weak self] in
            self?.hideLoadingIndicator()
            let alert = UIAlertController(title: "T n C",
                                          message: "Terms And condition fetched", preferredStyle: .alert)
            let okButton = UIAlertAction(title: "Agree",
                                         style: .default,
                                         handler: { _ in self?.termsAndConditionsAgreed() })
            alert.addAction(okButton)
            self?.present(alert, animated: true)
        }
    }

    @objc func termsAndConditionsAgreed() {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }
        let json: [String: String] = ["mobileNumber": number, "fcmToken": fcmToken]
        interface.updateConsent(jsonObject: json,
                                completionHandler: { data in
            TridentityHeadlessSDKInterface.shared.getSMSToken { smsData in
                self.sdkStatusUpdate(data: smsData)
            }
        })
    }

    func deviceRegistrationSuccessful(data: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }

        if enableDeviceBinding {
            //   interface.getSMSToken(statusDelegate: self)
        } else {
            let json: [String: String] = ["mobileNumber": number]
            interface.checkRegistrationStatus(jsonObject: json) { eventDetails in
                self.sdkStatusUpdate(data: eventDetails)
            }
        }
    }

    @IBAction func checkRegStatusTapped(_ sender: Any) {
        let json: [String: String] = ["mobileNumber": number]
        interface.checkRegistrationStatus(jsonObject: json) { eventDetails in
            if let statusCode = eventDetails["code"] as? Int {
                let subParam = eventDetails["subParam"] as? [String: Any] ?? [:]
                let customerStatus = subParam["customerStatus"] as? String ?? ""
                let alert = UIAlertController(title: "status code\(statusCode)",
                                              message: "\(customerStatus)",
                                              preferredStyle: .alert)
                let okButton = UIAlertAction(title: "Ok", style: .default)
                alert.addAction(okButton)
                DispatchQueue.main.async { [weak self] in
                    self?.present(alert, animated: true)
                }
            }
        }
        //
        //         interface.getConsentEligibility(statusDelegate: self)
    }

    @IBAction func getFeaturesTapped(_ sender: Any) {
        TridentityHeadlessSDKInterface.shared.getFeatures(statusDelegate: self)
    }

    @IBAction func updateFCMTapped(_ sender: Any) {
        interface.registerFCM(fcmToken: fcmToken,
                              statusDelegate: self)
    }

    func deregistrationSuccessful(data: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.hideLoadingIndicator()
            let alert = UIAlertController(title: "Deregistered", message: "De-Registration Successful", preferredStyle: .alert)
            let okButton = UIAlertAction(title: "Ok", style: .default)
            alert.addAction(okButton)
            self?.present(alert, animated: true)
        }
    }

    func registrationSuccessful(data: [String: Any]) {
        print("Headless SDK Output \(data)")
        if let status = data["status"] as? String, status == "SUCCESS" {
            UserDefaults.standard.setValue(true, forKey: "headlessAppCustomerId")
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                hideLoadingIndicator()
                let alert = UIAlertController(title: "Registered",
                                              message: "Registration Successful",
                                              preferredStyle: .alert)
                let okButton = UIAlertAction(title: "Ok", style: .default)
                alert.addAction(okButton)
                present(alert, animated: true)
            }
        } else if let status = data["status"] as? String, status == "FAILED",
                  let code = data["code"] as? Int, (code == 206 || code == 207){
            DispatchQueue.main.async { [weak self] in
                UserDefaults.standard.setValue(true, forKey: "headlessAppCustomerId")
                let alert = UIAlertController(title: "Registered",
                                              message: "Registration Successful",
                                              preferredStyle: .alert)
                let okButton = UIAlertAction(title: "Ok", style: .default)
                alert.addAction(okButton)
                self?.present(alert, animated: true)
            }
        } else {
            DispatchQueue.main.async { [weak self] in
                let alert = UIAlertController(title: "Registration failed",
                                              message: "Registration failed",
                                              preferredStyle: .alert)
                let okButton = UIAlertAction(title: "Ok", style: .default)
                alert.addAction(okButton)
                self?.present(alert, animated: true)
            }
        }
    }

    func showTransactionAlert(push: TransactionDetail, clientId: String) {
        DispatchQueue.main.async { [weak self] in
            self?.hideLoadingIndicator()
            let alert = UIAlertController(title: "Transaction request", message: "", preferredStyle: .alert)
            let acceptButton = UIAlertAction(title: "Accept", style: .default, handler: {_ in
                self?.acceptTransaction(push, clientId: clientId)
            })
            let declineButton = UIAlertAction(title: "Decline", style: .default, handler: { _ in
                self?.declineTransaction(push: push, clientId: clientId)
            })
            alert.addAction(acceptButton)
            alert.addAction(declineButton)
            self?.present(alert, animated: true)
        }
    }

    @objc func acceptTransaction(_ push: TransactionDetail, clientId: String) {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }

        let json: [String: String] = ["txnId": push.transactionId,
                                      "status": PushStatus.accept.rawValue,
                                      "clientId": clientId]
        interface.processTransaction(jsonObject: json, statusDelegate: self)
    }

    @objc func declineTransaction(push: TransactionDetail, clientId: String) {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }
        let json: [String: String] = ["txnId": push.transactionId,
                                      "status": PushStatus.decline.rawValue,
                                      "clientId": clientId]
        interface.processTransaction(jsonObject: json, statusDelegate: self)
    }

    func transactionUpdatedSuccessfully(data: [String : Any]) {
        if let message = data["message"] as? String {
            let alert = UIAlertController(title: "Update Transaction", message: message, preferredStyle: .alert)
            let okButton = UIAlertAction(title: "OK", style: .default)

            alert.addAction(okButton)
            DispatchQueue.main.async {
                self.present(alert, animated: true)
            }
        }
    }

    func offlineOtpReceived(data: [String: Any]) {
        hideLoadingIndicator()
        if let offlineOtp = data["offlineOtp"] as? String, let offlineOtpData = data["dataKey"] as? String {
            let alert = UIAlertController(title: offlineOtp, message: offlineOtpData, preferredStyle: .alert)
            let okButton = UIAlertAction(title: "OK", style: .default)

            alert.addAction(okButton)
            DispatchQueue.main.async {
                self.present(alert, animated: true)
            }
        }
    }

    func featureReceived(data: [String: Any]) {
        hideLoadingIndicator()
        if let message = data["message"] as? String {
            let alert = UIAlertController(title: "Feature Data", message: message, preferredStyle: .alert)
            let okButton = UIAlertAction(title: "OK", style: .default)

            alert.addAction(okButton)
            DispatchQueue.main.async {
                self.present(alert, animated: true)
            }
        }
    }

    func transactionHistoryFetched(data: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.hideLoadingIndicator()
        }
        var transactions: [HistoryResponseModel] = []
        if let subParam = data["subParam"] as? [String: Any],
           let transactionArray = subParam["txnHistory"] as? [[String: Any]] {
            for transaction in transactionArray {
                if let amount = transaction["amount"] as? String,
                   let merchantName = transaction["merchant"] as? String,
                   let transactionId = transaction["txnId"] as? String,
                   let authenticationType = transaction["authType"] as? String,
                   let timeStamp = transaction["timeStamp"] as? Double,
                   let title = transaction["title"] as? String,
                   let expiryTime = transaction["expiryTime"] as? Double,
                   let reason = transaction["reason"] as? String {
                    let transactionObject = HistoryResponseModel(title: title,
                                                                 reason: reason,
                                                                 authType: authenticationType,
                                                                 timeStamp: timeStamp,
                                                                 expiryTime: expiryTime,
                                                                 txnId: transactionId,
                                                                 amount: amount,
                                                                 merchant: merchantName)
                    transactions.append(transactionObject)
                }
            }
            // print("Headless SDK Output:::: \(transactions)")
        }
        DispatchQueue.main.async {[self] in
            guard let transactionViewController = TransactionViewController.load(from: .parentClientAppStoryBoard) as? TransactionViewController else {return}
            transactionViewController.transactions = transactions
            self.navigationController?.pushViewController(transactionViewController, animated: true)
        }
    }
}

extension HeadlessSampleAppViewController: HeadlessSDKProtocol, TridentityMFASDKProtocol {
    func sdkStatusUpdate(data: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.hideLoadingIndicator()
        }

        print("Headless SDK Output \(data)")

        guard let statusCode = data["code"] as? Int else { return }
        let dataKey = data["dataKey"] as? String

        switch statusCode {
        case 200:
            handleSuccessStatus(data: data, dataKey: dataKey)
        default:
            handleOtherStatuses(data: data, statusCode: statusCode, dataKey: dataKey)
        }
    }

    private func handleSuccessStatus(data: [String: Any], dataKey: String?) {
        switch dataKey {
        case "featureData":
            featureReceived(data: data)

        case "termsAndConditionsData":
            termsAndConditionsFetchd()

        case "historyData":
            transactionHistoryFetched(data: data)

        case "offlineOtpData":
            offlineOtpReceived(data: data)

        case "deregistrationData":
            UserDefaults.standard.set(false, forKey: "headlessAppCustomerId")
            DispatchQueue.main.async { [weak self] in
                self?.mobileNumberTextField.text = ""
                self?.deregistrationSuccessful(data: data)
            }

        case "paymentStatusData":
            transactionUpdatedSuccessfully(data: data)

        case "smsDeliveryData":
            handleSmsDeliveryData(data: data)

        default:
            handleVendorNumberAndPayload(data: data)
        }
    }

    private func handleVendorNumberAndPayload(data: [String: Any]) {
        guard let mobileNumber = data["vendorNumber"] as? String,
              let payload = data["payload"] as? String else { return }

        if enableSendSmsFromApp {
            sendSms(messageBody: payload, number: mobileNumber)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.showLoadingIndicator()
            }
            TridentityHeadlessSDKInterface.shared.intiateSimBinding(jsonObject: data,
                                                                    viewController: self,
                                                                    statusDelegate: self)
        }
    }

    private func handleSmsDeliveryData(data: [String: Any]) {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }
        let json: [String: String] = ["mobileNumber": number]
        TridentityHeadlessSDKInterface.shared.checkRegistrationStatus(jsonObject: json) { eventDetails in
            self.sdkStatusUpdate(data: eventDetails)
        }
    }

    private func handleOtherStatuses(data: [String: Any], statusCode: Int, dataKey: String?) {
        var message = data["message"] as? String ?? "something_went_wrong_please_try_again"

        if let dataKey = dataKey {
            switch dataKey {
            case "getSmsData" where !enableConsent && client == .HEADLESS:
                message = "Please enable consent"

            case "bindingResponse" where !enableDeviceBinding && client == .HEADLESS:
                message = "Please enable device binding"

            case "bindingData":
                UserDefaults.standard.setValue(false, forKey: "headlessAppCustomerId")

            case "isSmsSent":
                message = "Failed to send sms"

            default:
                break
            }
        }

        presentAlert(withStatusCode: statusCode, message: message)
    }

    private func presentAlert(withStatusCode statusCode: Int, message: String) {
        let alert = UIAlertController(title: String(statusCode), message: message, preferredStyle: .alert)
        let okButton = UIAlertAction(title: "OK", style: .default)
        alert.addAction(okButton)

        DispatchQueue.main.async { [weak self] in
            if statusCode == 1 || statusCode == 2 || statusCode == 3 || statusCode == 7 || statusCode == 26 {
                UserDefaults.standard.set(false, forKey: "headlessAppCustomerId")
                UserDefaults.standard.setValue("", forKey: "AppClientId")
                UserDefaults.standard.setValue("", forKey: "AppEnviromentKey")
                self?.present(alert, animated: true)
            } else if statusCode == 14 {
                self?.composeMessageViewController?.dismiss(animated: true, completion: {
                    self?.present(alert, animated: true)
                })
            } else {
                self?.present(alert, animated: true)
            }
        }
    }

}

#if HEADLESS
extension HeadlessSampleAppViewController: MFMessageComposeViewControllerDelegate {
    func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                      didFinishWith result: MessageComposeResult) {
        switch result {
        case .cancelled:
            DispatchQueue.main.async {
                controller.dismiss(animated: true, completion: { [weak self] in
                    guard let self = self else { return }
                    TridentityHeadlessSDKInterface.shared.failedToSendSmS(statusDelegate: self)
                })
            }
        case .sent:
            DispatchQueue.main.async {
                controller.dismiss(animated: true, completion: { [weak self] in
                    guard let self = self else { return }
                    showLoadingIndicator()
                    let json: [String: String] = ["mobileNumber": number]
                    TridentityHeadlessSDKInterface.shared.checkRegistrationStatus(jsonObject: json) { eventDetails in
                        self.sdkStatusUpdate(data: eventDetails)
                    }
                })
            }
            self.composeMessageViewController = nil
        case .failed:
            DispatchQueue.main.async {
                controller.dismiss(animated: true, completion: { [weak self] in
                    guard let self = self else { return }
                    TridentityHeadlessSDKInterface.shared.failedToSendSmS(statusDelegate: self)
                })
            }
        default:
            DispatchQueue.main.async {
                controller.dismiss(animated: true, completion: { [weak self] in
                    guard let self = self else { return }
                    TridentityHeadlessSDKInterface.shared.failedToSendSmS(statusDelegate: self)
                })
            }
        }
        self.composeMessageViewController = nil
    }
}
#endif

// MARK: IBActions
extension HeadlessSampleAppViewController {
    @IBAction func mobNumTxtfldTapped(_ sender: UITextField) {
        number = sender.text ?? ""
    }

    @IBAction func txnIdTxtFldTapped(_ sender: UITextField) {
        txnId = sender.text ?? ""
    }

    @IBAction func consentSwitchTapped(_ sender: UISwitch) {
        enableConsent = sender.isOn
    }

    @IBAction func deviceBindingSwitchTapped(_ sender: UISwitch) {
        enableDeviceBinding = sender.isOn
        enableSendSmsFromAppSwitch.isHidden = !sender.isOn
        sendSmsFromSDKLabel.isHidden = !sender.isOn
    }

    @IBAction func sendSmsFromAppTapped(_ sender: UISwitch) {
        enableSendSmsFromApp = sender.isOn
    }

    @IBAction func registerButtonTapped(_ sender: Any) {
        TridentityHeadlessSDKInterface.shared.registerFCM(fcmToken: fcmToken,
                                                          statusDelegate: self)
        view.endEditing(true)
        number = mobileNumberTextField.text ?? ""
        enableConsent = enableConsentSwitch.isOn
        enableDeviceBinding = enableDeviceBindingSwitch.isOn
        let finalCustomerId = UserDefaults.standard.value(forKey: "headlessAppCustomerId") as? Bool ?? false
        if finalCustomerId {
            let alert = UIAlertController(title: "App", message: "Customer already registered", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Ok", style: .default))
            DispatchQueue.main.async {
                self.present(alert, animated: true)
            }
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.showLoadingIndicator()
            }
            if enableConsent {
                TridentityHeadlessSDKInterface.shared.fetchTnc(statusDelegate: self)
            } else if !enableConsent && enableDeviceBinding {
                // TridentityHeadlessSDKInterface.shared.getSMSToken(statusDelegate: self)
            } else if !enableConsent && !enableDeviceBinding {
                // CRED
                let json: [String: String] = ["mobileNumber": number]
                TridentityHeadlessSDKInterface.shared.checkRegistrationStatus(jsonObject: json) { eventDetails in
                    self.hideLoadingIndicator()
                    self.registrationSuccessful(data: eventDetails)
                }
            }
        }
    }

    @IBAction func offlineOtpButtonTapped(_ sender: Any) {
        showLoadingIndicator()
#if HEADLESS
        TridentityHeadlessSDKInterface.shared.getOfflineOtp(statusDelegate: self)
#elseif MFA
        showTransactionAlert()
#endif
    }

    @IBAction func viewPassbookButtonTapped(_ sender: Any) {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }
        let param: [String: Any] = ["limit": 10, "offset": 0]
#if HEADLESS
        interface.fetchTransactionHistory(jsonObject: param,
                                          statusDelegate: self)
#endif
    }

    @IBAction func deregisterButtonTapped(_ sender: Any) {
        DispatchQueue.main.async { [weak self] in
            self?.showLoadingIndicator()
        }
#if HEADLESS
        interface.deRegisterUser(bctids: [""], statusDelegate: self)
#elseif MFA
        interface.deRegisterUser(uid: getUID() ?? "", statusDelegate: self)
#endif
    }
}
