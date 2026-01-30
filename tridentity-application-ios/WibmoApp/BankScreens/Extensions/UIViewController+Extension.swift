//
//  UIViewController+Extension.swift
//  CD-BANK
//
//  Created by Amrendra Roy on 25/06/23.
//

import UIKit

extension UIViewController {
    class func load<T: UIViewController>(from storyboard: STORYBOARD) -> T {
        let identifier = String(describing: self)
        let storyboard = UIStoryboard(name: storyboard.rawValue, bundle: Bundle(for: TDYLocalSettingsViewController.self))
        return storyboard.instantiateViewController(withIdentifier: identifier) as! T
    }
}

