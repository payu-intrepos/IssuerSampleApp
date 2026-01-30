//
//  ScreenCtrl.swift
//  WibmoApp
//
//  Created by mamatha YN on 01/02/21.
//https://medium.com/@anhtu.khtn/an-easy-way-to-instantiate-uiviewcontroller-uiview-from-storyboard-xib-with-generic-in-swift-330b9e6e2ff3

import UIKit

enum STORYBOARD: String {
    case board = "LoginID"
    case Register = "RegisterID"
    case SDKSCreen = "SDKSCreen"
    case notification = "TransactionNotifyAppVC"
    case navigation = "NavID"
    case trnx = "TransactionHistoryVC12"
    case totp = "otpID"
    case stateComplete = "showStatus"
    case mpin = "mPinSet"
    case finger = "fingerprint"
    
    case parentClientAppStoryBoard = "ParentApp"
}

class ScreenCtrl {
    var homectrl: HomeController?
    var navController:UINavigationController?
    
    // MARK: - Init
    init() {
        if let navi = UINavigationController.load(from: .parentClientAppStoryBoard) as? UINavigationController {
            self.navController = navi
        }
    }
    
    // MARK: - View Controller Loading
    static func load<T>(viewCtrlType: T.Type,
                        from storyboardId: String? = nil) -> T?
    {
        var userInter: T?
        if let identifier = storyboardId {
            
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            userInter = storyboard.instantiateViewController(withIdentifier: identifier) as? T
            
        } else  {
            let view = Bundle.main.loadNibNamed(String(describing:T.self),
                                                owner: nil,
                                                options: nil)?.first
            userInter = view as? T
        }
        return userInter
    }
    
    func goHome() {
        DispatchQueue.main.async {[self] in
            guard let homeViewCtrl = HomeController.load(from: .parentClientAppStoryBoard) as? HomeController else {return}
            print("Home VC by load = \(homeViewCtrl)")
            
            self.navController?.pushViewController(homeViewCtrl, animated: false)
            
            homectrl = homeViewCtrl
        }
    }
    
    
    @objc func createConfig(){
        
        let settingViewController = TDYLocalSettingsViewController.load(from: .parentClientAppStoryBoard)
        navController?.pushViewController(settingViewController, animated: true)
        
    }
    
    func checkAndCreateVC<T>(_ obj:T.Type, forID identifier:STORYBOARD){
        
        if let vCtrl = ScreenCtrl.load(viewCtrlType: obj,
                                       from: identifier.rawValue) {
            navController?.pushViewController(vCtrl as! UIViewController, animated: true)
        }
    }
    
    func setRightLogo(_ item: UINavigationItem){
        
        //let Bimg = UIImage(named: "bankLogo")!.withRenderingMode(UIImage.RenderingMode.alwaysOriginal)
        let rightBtn = UIBarButtonItem.init(title: "Setting", style: .plain, target: self, action: #selector(createConfig))
//        let scanBtn = UIBarButtonItem.init(image: UIImage(named: "noun-qr-code-scanner-59262"),style: .plain, target: self, action: #selector(scanTapped))
        item.rightBarButtonItems = [rightBtn]
    }
}

