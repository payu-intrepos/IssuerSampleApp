//
//  UIViewController+Extensions.swift
//  WibmoApp
//
//  Created by Kamalesh Kumar on 30/04/25.
//

import UIKit

extension UIViewController {

    // Easily access and set navigation bar color from any view controller
    var navigationBackgroundColor: UIColor? {
        get {
            if #available(iOS 13.0, *) {
                return navigationController?.navigationBar.standardAppearance.backgroundColor
            } else {
                return navigationController?.navigationBar.barTintColor
            }
        }
        set {
            if let color = newValue {
                navigationController?.setBackgroundColor(color, tintColor: navigationTintColor ?? .black)
            }
        }
    }

    var navigationTintColor: UIColor? {
        get {
            if #available(iOS 13.0, *) {
                return navigationController?.navigationBar.standardAppearance.backgroundColor
            } else {
                return navigationController?.navigationBar.barTintColor
            }
        }
        set {
            if let color = newValue {
                navigationController?.setBackgroundColor(navigationBackgroundColor ?? .black, tintColor: color)
            }
        }
    }
}

// MARK: - UINavigationController Extension
extension UINavigationController {

    // Set navigation background color for this specific controller
    func setBackgroundColor(_ color: UIColor, tintColor: UIColor) {
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = color

            // Preserve other appearance settings
            appearance.titleTextAttributes = navigationBar.standardAppearance.titleTextAttributes
            appearance.largeTitleTextAttributes = navigationBar.standardAppearance.largeTitleTextAttributes
            appearance.titleTextAttributes = [.foregroundColor: tintColor]
            appearance.largeTitleTextAttributes = [.foregroundColor: tintColor]

            navigationBar.standardAppearance = appearance
            navigationBar.compactAppearance = appearance
            navigationBar.scrollEdgeAppearance = appearance
            UINavigationBar.appearance().tintColor = tintColor
            if #available(iOS 15.0, *) {
                navigationBar.compactScrollEdgeAppearance = appearance
            }
        } else {
            navigationBar.barTintColor = color
        }
    }

}
