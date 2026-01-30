//
//  TDYLocalSettingsViewController.swift
//  TridentitySDK
//
//  Created by Amrendra Roy on 11/08/23.
//

import UIKit
import TridentitySDK

struct EnviromentSettings {
    
    static var env: String = "UAT"
    static var clientId: String = ""
    
    func getEnvAndClientId() -> (String, String) {
        guard let userConfig = UserDefaults.standard.object(forKey: "SelectedEnvironmentConfiguration") as? [String],
              !userConfig.isEmpty
               else {
            return (EnviromentSettings.env, EnviromentSettings.clientId)
        }
        let envAndConfig = (userConfig.first ?? EnviromentSettings.env, userConfig.last ??  EnviromentSettings.clientId)
        return (envAndConfig.0, envAndConfig.1)
    }
    
    func updateSelectedClientName() {
        let clientName = UserDefaults.standard.value(forKey: "SelectedCleintNameConfiguration") as? String ?? Client.NonSeamless.rawValue
        // Uncommnet for TridentitySDK Target
//        TridentitySDKInterface.shared.configureClient(clientIdentifier: clientName)
    }
}

class TDYLocalSettingsViewController: UIViewController {

    @IBOutlet weak var appVersionNumber: UILabel!
    @IBOutlet weak var updateConfig: UIButton!
    @IBOutlet weak var infoLabel: UILabel!
    
    // Programmatically created UI elements
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    
    // Bank picker components
    private var bankTitleLabel: UILabel!
    private var bankPicker: UIPickerView!
    private var bankSelectedLabel: UILabel!
    
    // Environment picker components
    private var environmentTitleLabel: UILabel!
    private var environmentPicker: UIPickerView!
    private var environmentSelectedLabel: UILabel!
    
    // Client ID picker components
    private var clientIdTitleLabel: UILabel!
    private var clientIdPicker: UIPickerView!
    private var clientIdSelectedLabel: UILabel!
    
    // Data sources
    private var banks: [Client] = [.NonSeamless]
    private var environments: [String] = []
    private var clientIds: [String] = []
    
    // Configuration data
    private var bankConfigurations: [Client: [[String: String]]] = [:]
    
    // Selected values
    private var selectedBank: Client = .NonSeamless
    private var selectedEnvironment: String = ""
    private var selectedClientId: String = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupBankConfigurations()
        setupUI()
        setupPickers()
        loadInitialSelection()
    }
    
    private func setupUI() {
        if let version = Bundle.main.releaseVersionNumber, let buildV = Bundle.main.buildVersionNumber {
            appVersionNumber.text = "v\(version)(\(buildV))"
        }
        updateConfig.isEnabled = false
        
        setupScrollAndContentView()
        createPickerComponents()
        setupConstraints()
    }
    
    private func setupScrollAndContentView() {
        // Create scroll view
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        view.addSubview(scrollView)
        
        // Create content view
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
    }
    
    private func createPickerComponents() {
        // Bank components
        bankTitleLabel = createTitleLabel(text: "Select Bank")
        bankPicker = createPickerView()
        bankSelectedLabel = createSelectedLabel(text: "Selected: None")
        
        // Environment components
        environmentTitleLabel = createTitleLabel(text: "Select Environment")
        environmentPicker = createPickerView()
        environmentSelectedLabel = createSelectedLabel(text: "Selected: None")
        
        // Client ID components
        clientIdTitleLabel = createTitleLabel(text: "Select Client ID")
        clientIdPicker = createPickerView()
        clientIdSelectedLabel = createSelectedLabel(text: "Selected: None")
        
        // Add all components to content view
        [bankTitleLabel, bankPicker, bankSelectedLabel,
         environmentTitleLabel, environmentPicker, environmentSelectedLabel,
         clientIdTitleLabel, clientIdPicker, clientIdSelectedLabel].forEach {
            contentView.addSubview($0)
        }
    }
    
    private func createTitleLabel(text: String) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = .label
        label.textAlignment = .left
        return label
    }
    
    private func createPickerView() -> UIPickerView {
        let picker = UIPickerView()
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.backgroundColor = UIColor.systemBackground
        picker.layer.borderWidth = 1
        picker.layer.borderColor = UIColor.systemGray4.cgColor
        picker.layer.cornerRadius = 8
        return picker
    }
    
    private func createSelectedLabel(text: String) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemBlue
        label.textAlignment = .center
        label.backgroundColor = UIColor.systemGray6
        label.layer.cornerRadius = 6
        label.layer.masksToBounds = true
        return label
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view constraints
            scrollView.topAnchor.constraint(equalTo: appVersionNumber.bottomAnchor, constant: 0),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            scrollView.bottomAnchor.constraint(equalTo: infoLabel.topAnchor, constant: -20),
            
            // Content view constraints
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Bank section constraints
            bankTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            bankTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            bankTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            bankPicker.topAnchor.constraint(equalTo: bankTitleLabel.bottomAnchor, constant: 8),
            bankPicker.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            bankPicker.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            bankPicker.heightAnchor.constraint(equalToConstant: 120),
            
            bankSelectedLabel.topAnchor.constraint(equalTo: bankPicker.bottomAnchor, constant: 8),
            bankSelectedLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            bankSelectedLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            bankSelectedLabel.heightAnchor.constraint(equalToConstant: 30),
            
            // Environment section constraints
            environmentTitleLabel.topAnchor.constraint(equalTo: bankSelectedLabel.bottomAnchor, constant: 30),
            environmentTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            environmentTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            environmentPicker.topAnchor.constraint(equalTo: environmentTitleLabel.bottomAnchor, constant: 8),
            environmentPicker.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            environmentPicker.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            environmentPicker.heightAnchor.constraint(equalToConstant: 120),
            
            environmentSelectedLabel.topAnchor.constraint(equalTo: environmentPicker.bottomAnchor, constant: 8),
            environmentSelectedLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            environmentSelectedLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            environmentSelectedLabel.heightAnchor.constraint(equalToConstant: 30),
            
            // Client ID section constraints
            clientIdTitleLabel.topAnchor.constraint(equalTo: environmentSelectedLabel.bottomAnchor, constant: 30),
            clientIdTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            clientIdTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            clientIdPicker.topAnchor.constraint(equalTo: clientIdTitleLabel.bottomAnchor, constant: 8),
            clientIdPicker.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            clientIdPicker.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            clientIdPicker.heightAnchor.constraint(equalToConstant: 120),
            
            clientIdSelectedLabel.topAnchor.constraint(equalTo: clientIdPicker.bottomAnchor, constant: 8),
            clientIdSelectedLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            clientIdSelectedLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            clientIdSelectedLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            clientIdSelectedLabel.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    private func setupBankConfigurations() {

        // Add Standard configuration
        bankConfigurations[.NonSeamless] = [
            ["UAT": "Enter your Client ID here"],
            ["PROD": "Enter your Client ID here"]
        ]
    }
    
    private func setupPickers() {
        bankPicker.delegate = self
        bankPicker.dataSource = self
        environmentPicker.delegate = self
        environmentPicker.dataSource = self
        clientIdPicker.delegate = self
        clientIdPicker.dataSource = self
        
        // Set initial bank selection
        selectedBank = ClientAppSchemeManager.shared.clientAppName
        if let bankIndex = banks.firstIndex(of: selectedBank) {
            bankPicker.selectRow(bankIndex, inComponent: 0, animated: false)
        }
        
        updateEnvironmentPicker()
    }
    
    private func loadInitialSelection() {
        // Set initial bank selection
        selectedBank = ClientAppSchemeManager.shared.clientAppName
        if let bankIndex = banks.firstIndex(of: selectedBank) {
            bankPicker.selectRow(bankIndex, inComponent: 0, animated: false)
            bankSelectedLabel.text = "Selected: \(selectedBank.rawValue)"
        }
        
        updateEnvironmentPicker()
        
        // Load saved configuration if available
        if let userConfig = UserDefaults.standard.object(forKey: "SelectedEnvironmentConfiguration") as? [String],
           userConfig.count > 1 {
            let savedEnv = userConfig[0]
            let savedClientId = userConfig[1]
            
            // Find and select the matching configuration
            if let bankConfig = bankConfigurations[selectedBank] {
                for (_, envConfig) in bankConfig.enumerated() {
                    if let env = envConfig.keys.first,
                       let clientId = envConfig.values.first,
                       env.lowercased() == savedEnv.lowercased() && clientId == savedClientId {
                        
                        if let envIndex = environments.firstIndex(of: env) {
                            environmentPicker.selectRow(envIndex, inComponent: 0, animated: false)
                            selectedEnvironment = env
                            environmentSelectedLabel.text = "Selected: \(selectedEnvironment)"
                        }
                        
                        updateClientIdPicker()
                        
                        if let clientIndex = clientIds.firstIndex(of: clientId) {
                            clientIdPicker.selectRow(clientIndex, inComponent: 0, animated: false)
                            selectedClientId = clientId
                            clientIdSelectedLabel.text = "Selected: \(selectedClientId)"
                        }
                        
                        validateSelection()
                        break
                    }
                }
            }
        } else {
            // Set default UAT selection
            if let uatIndex = environments.firstIndex(of: "UAT") {
                environmentPicker.selectRow(uatIndex, inComponent: 0, animated: false)
                selectedEnvironment = "UAT"
                environmentSelectedLabel.text = "Selected: \(selectedEnvironment)"
                updateClientIdPicker()
                if !clientIds.isEmpty {
                    clientIdPicker.selectRow(0, inComponent: 0, animated: false)
                    selectedClientId = clientIds[0]
                    clientIdSelectedLabel.text = "Selected: \(selectedClientId)"
                }
                validateSelection()
            }
        }
    }
    
    private func updateEnvironmentPicker() {
        guard let bankConfig = bankConfigurations[selectedBank] else { return }
        
        environments = bankConfig.compactMap { $0.keys.first }
        environmentPicker.reloadAllComponents()
        
        // Reset selections
        selectedEnvironment = ""
        selectedClientId = ""
        clientIds.removeAll()
        clientIdPicker.reloadAllComponents()
        
        // Update labels
        environmentSelectedLabel.text = "Selected: None"
        clientIdSelectedLabel.text = "Selected: None"
        
        // Select first environment by default
        if !environments.isEmpty {
            environmentPicker.selectRow(0, inComponent: 0, animated: false)
            selectedEnvironment = environments[0]
            environmentSelectedLabel.text = "Selected: \(selectedEnvironment)"
            updateClientIdPicker()
        }
        
        validateSelection()
    }
    
    private func updateClientIdPicker() {
        guard let bankConfig = bankConfigurations[selectedBank] else { return }
        
        clientIds.removeAll()
        
        // Find client IDs for selected environment
        for envConfig in bankConfig {
            if let env = envConfig.keys.first, env == selectedEnvironment {
                if let clientId = envConfig.values.first {
                    clientIds.append(clientId)
                }
            }
        }
        
        clientIdPicker.reloadAllComponents()
        
        // Select first client ID by default
        if !clientIds.isEmpty {
            clientIdPicker.selectRow(0, inComponent: 0, animated: false)
            selectedClientId = clientIds[0]
            clientIdSelectedLabel.text = "Selected: \(selectedClientId)"
        } else {
            selectedClientId = ""
            clientIdSelectedLabel.text = "Selected: None"
        }
        
        validateSelection()
    }
    
    private func validateSelection() {
        updateConfig.isEnabled = !selectedEnvironment.isEmpty && !selectedClientId.isEmpty
    }

    @IBAction func didTappedUpdateConfiguration(_ sender: UIButton) {
        guard !selectedEnvironment.isEmpty && !selectedClientId.isEmpty else {
            updateConfig.isEnabled = false
            return
        }
        
        // Handle acsQA special case
        let finalEnv = selectedEnvironment.caseInsensitiveCompare("acsQA") == .orderedSame ? "qa" : selectedEnvironment.lowercased()
        
        // Update environment settings
        EnviromentSettings.env = finalEnv
        EnviromentSettings.clientId = selectedClientId
        
        // Save configuration to UserDefaults
        let configValues = [finalEnv, selectedClientId]
        UserDefaults.standard.set(configValues, forKey: "SelectedEnvironmentConfiguration")
        UserDefaults.standard.synchronize()
        
        if self.navigationController?.viewControllers.count ?? 0 == 0 {
            self.dismiss(animated: true)
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
}

// MARK: - UIPickerViewDataSource & UIPickerViewDelegate
extension TDYLocalSettingsViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        switch pickerView {
        case bankPicker:
            return banks.count
        case environmentPicker:
            return environments.count
        case clientIdPicker:
            return clientIds.count
        default:
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        switch pickerView {
        case bankPicker:
            return banks[row].rawValue
        case environmentPicker:
            return environments[row]
        case clientIdPicker:
            // Mask the client ID for display
            return clientIds[row]
        default:
            return nil
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        switch pickerView {
        case bankPicker:
            selectedBank = banks[row]
            UserDefaults.standard.set(selectedBank.rawValue, forKey: "SelectedCleintNameConfiguration")
            UserDefaults.standard.synchronize()
            // Uncommnet for TridentitySDK Target
//            TridentitySDKInterface.shared.configureClient(clientIdentifier: selectedBank.rawValue.lowercased())
            bankSelectedLabel.text = "Selected: \(selectedBank.rawValue)"
            updateEnvironmentPicker()
            
        case environmentPicker:
            if row < environments.count {
                selectedEnvironment = environments[row]
                environmentSelectedLabel.text = "Selected: \(selectedEnvironment)"
                updateClientIdPicker()
            }
            
        case clientIdPicker:
            if row < clientIds.count {
                selectedClientId = clientIds[row]
                clientIdSelectedLabel.text = "Selected: \(selectedClientId)"
                validateSelection()
            }
            
        default:
            break
        }
    }
}
