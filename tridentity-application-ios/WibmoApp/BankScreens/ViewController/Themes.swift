////
////  ThemeData.swift
////  WibmoApp
////
////  Created by shailendra on 18/02/25.
////
//
//import Foundation
//
//// Define Structs for the JSON Structure


//struct ThemeConstant {
//
//    // MARK: - UI - Customization
//    static let headingCustomization = HeadingThemeCustomization(textColor: "#008000",
//                                                                fontName: "DancingScript-Regular",
//                                                                fontSize: 35,
//                                                                backgroundColor: "#964B00")
//    static let subHeadingThemeCustomization = SubHeadingThemeCustomization(textColor: "#FFFFFF",
//                                                                           fontName: "DancingScript-Regular",
//                                                                           fontSize: 15,
//                                                                           backgroundColor: "#008000")
//    static let primaryCustomButtonCustomization = PrimaryCustomButtonCustomization(enabledBackgroundColor: "#FFFFFF",
//                                                                                   enabledTextColor: "#FFFFFF",
//                                                                                   disabledBackgroundColor: "#964B00",
//                                                                                   disabledTextColor: "#964B00")
//    static let secondaryCustomButtonCustomization = SecondaryCustomButtonCustomization(enabledBackgroundColor: "#008000",
//                                                                                       enabledTextColor: "#FFFF00",
//                                                                                       disabledBackgroundColor: "#964B00",
//                                                                                       disabledTextColor: "#ff0000")
//    static let toolbarCustomization = ToolbarThemeCustomization(textColor: "#FFFF00",
//                                                                fontName: "DancingScript-Regular",
//                                                                fontSize: 25,
//                                                                backgroundColor: "#008000")
//
//    static let buttonCustomization = ButtonCustomization(primaryButtonCustomization: primaryCustomButtonCustomization,
//                                                         secondaryButtonCustomization: secondaryCustomButtonCustomization, fontName: "DancingScript-Regular", cornerRadius: 15)
//
//    static let labelCustomization = LabelCustomization(headingCustomization: headingCustomization,
//                                                       subHeadingCustomization: subHeadingThemeCustomization)
//
//
//
//    // MARK: - Text - Customization
//    static let bottomSheetSimBindingProcessingPopupConfiguration = BottomSheetSimBindingProcessingPopupConfiguration(topHeaderText: "Set-up Biometric",
//                                                                                                                     topSubHeaderText: "Please wait",
//                                                                                                                     headerTextForContents: "Verifying Details",
//                                                                                                                     subTextForContents: "This may take a moment.",
//                                                                                                                     numberVerificationProcessingText: "Please wait while we verify your mobile number...",
//                                                                                                                     numberVerifiedText: "Mobile number successfully verified.",
//                                                                                                                     biometricSetupText: "Biometric set-up",
//                                                                                                                     biometricVerifiedText: "Finalizing your biometric set-up..")
//
//    static let bottomSheetRegistrationSuccessfulPopupConfiguration = BottomSheetSuccessConfiguration(headerTextForContents: "Congratulations",
//                                                                                                     subTextForContents: "Flash Pay is setup now! All future payments can be done via your biometric verification.",
//                                                                                                     buttonText: "TAKING BACK TO MERCHANT")
//    static let bottomSheetFailureScreenConfiguration = BottomSheetFailureConfiguration(buttonText: "TAKING BACK TO MERCHANT")
//
//
//    static let uiCustomization = UICustomization(processingCircleColor: "F26522",
//                                                 buttonCustomization: buttonCustomization,
//                                                 toolbarCustomization: toolbarCustomization,
//                                                 labelCustomization: labelCustomization)
//
//    static let textCustomization = TextCustomization(bottomSheetSimBindingProcessingPopupConfiguration: bottomSheetSimBindingProcessingPopupConfiguration,
//                                              bottomSheetRegistrationSuccessfulPopupConfiguration: bottomSheetRegistrationSuccessfulPopupConfiguration,
//                                              bottomSheetFailureScreenConfiguration: bottomSheetFailureScreenConfiguration)
//    static let jsonString = ["uiCustomization": ["labelCustomization":
//                                                    ["subHeadingCustomization": ["fontSize": 15,
//                                                                                 "backgroundColor": "#008000",
//                                                                                 "textColor": "#FFFF00",
//                                                                                 "fontName": "Avenir-Regular"],
//                                                     "headingCustomization": ["fontName": "Avenir-Bold",
//                                                                              "fontSize": 35,
//                                                                              "backgroundColor": "#964B00",
//                                                                              "textColor": "#008000"]
//                                                    ],
//                                                "processingCircleColor": "#128242",
//                                                "buttonCustomization":
//                                                    ["secondaryButtonCustomization": ["enabledTextColor": "#FFFF00",
//                                                                                      "disabledTextColor": "#ff0000",
//                                                                                      "enabledBackgroundColor": "#008000",
//                                                                                      "disabledBackgroundColor": "#964B00"],
//                                                     "fontName": "Avenir-Regular",
//                                                     "cornerRadius": 15,
//                                                     "fontSize": 25,
//                                                     "primaryButtonCustomization": ["enabledBackgroundColor": "",
//                                                                                    "disabledTextColor": "",
//                                                                                    "enabledTextColor": "#FFFF00",
//                                                                                    "disabledBackgroundColor": "#ff0000"]
//                                                    ],
//                                                "toolbarCustomization": ["fontName": "Avenir-Regular",
//                                                                         "fontSize": 25,
//                                                                         "backgroundColor": "#008000",
//                                                                         "textColor": "#FFFF00"]
//                                               ],
//                            "textCustomization": ["bottomSheetRegistrationSuccessfulPopupConfiguration":
//                                                    ["topHeaderText": "",
//                                                     "topSubHeaderText": "",
//                                                     "headerTextForContents": "Congratulations",
//                                                     "subTextForContents": "Flash Pay is setup now! All future payments can be done via your biometric verification.",
//                                                     "buttonText": "TAKING BACK TO MERCHANT"],
//                                                  "bottomSheetFailureScreenConfiguration": ["topHeaderText": "",
//                                                     "topSubHeaderText": "",
//                                                     "headerTextForContents": "Could not verify mobile number",
//                                                     "subTextForContents": "There was an error verifying your mobile number. Please try in future payments again to enrol for biometric.",
//                                                     "buttonText": "TAKING BACK TO MERCHANT"],
//                                                  "bottomSheetSimBindingProcessingPopupConfiguration": ["topHeaderText": "Set-up Biometric",
//                                                     "topSubHeaderText": "Please wait",
//                                                     "headerTextForContents": "For verification, an sms might be sent from your phone. This action can only be taken once.",
//                                                     "subTextForContents": "This may take a moment.",
//                                                     "numberVerificationProcessingText": "Please wait while we verify your mobile number...",
//                                                     "numberVerifiedText": "MobileNumber Verified",
//                                                     "biometricSetupText": "Biometric set-up",
//                                                     "biometricVerifiedText": "Finalizing your biometric set-up.."],
//                                                  "consentScreenConfiguration": [
//                                                      "consentPopUpRegisterButtonText": "Register",
//                                                      "consentPopUpSkipButtonText": "Skip for now, I'll do it later"],
//                                                  "tncScreenConfiguration": [
//                                                      "consentPopUpOkButtonText": "Ok"],
//                                                  "transactionHistoryScreenConfiguration": [
//                                                      "appBarText": "Swipe to Pay",
//                                                      "topHeaderText": "Authentication History",
//                                                      "topSubHeaderText": "",
//                                                      "headerTextForContents": "",
//                                                      "subTextForContents": "",
//                                                      "bottomBarTransactionsText": "Transactions",
//                                                      "bottomBarOfflineOTPText": "Offline OTP"]
//                                                 ]
//                             ]
//}
