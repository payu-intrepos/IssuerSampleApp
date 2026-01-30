//
//  AppCtrl.swift
//  WibmoApp
//
//  Created by mamatha YN on 01/02/21.
//

import Foundation
import TridentitySDK
import UserNotifications
import UIKit

class AppCtrl {
    var screenCtrl: ScreenCtrl?
    var isNotificationRecieved = false

    private weak var auth = TridentitySDKInterface.shared
    
    init() {
        screenCtrl =  ScreenCtrl()
    }
    func updateToken(_ fcm: String){
//        auth!.fcmToken = fcm
    }
    
    func getDateFromTimeStamp(timeStamp : String) -> String {
        var  doubleText = Double(timeStamp)!
        doubleText = doubleText/1000.0
        let date = Date(timeIntervalSince1970: doubleText)
        let newFormatter = DateFormatter()
        newFormatter.dateFormat = "dd MMM YY, hh:mm:ss a"
        let dateString = newFormatter.string(from: date)
        return dateString
    }
    
    func setLastLoginTimeStamp() {
        let loginDate = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd MMM"
        let dateString = dateFormatter.string(from: loginDate)
        UserDefaults.standard.set(dateString, forKey: "LOGIN_DATE")
    }
    
    func getLoginTime() -> String?{
        return UserDefaults.standard.string(forKey: "LOGIN_DATE")
    }
    
    func getAppVers() -> String{
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String
        return "v" + appVersion
    }
}
