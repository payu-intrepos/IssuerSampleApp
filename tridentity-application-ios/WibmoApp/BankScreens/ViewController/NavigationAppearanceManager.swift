//
//  NavigationAppearanceManager.swift
//  TridentitySDK
//
//  Created by Kamalesh Kumar on 30/04/25.
//

import UIKit

class NavigationAppearanceManager {

    static let shared = NavigationAppearanceManager()

    private var _backgroundColor: UIColor = .systemBlue
    var backgroundColor: UIColor {
        get { return _backgroundColor }
        set {
            _backgroundColor = newValue
            applyGlobalAppearance()
        }
    }

    private var _tintColor: UIColor = .white
    var tintColor: UIColor {
        get { return _tintColor }
        set {
            _tintColor = newValue
            applyGlobalAppearance()
        }
    }

    private var _titleColor: UIColor = .white
    var titleColor: UIColor {
        get { return _titleColor }
        set {
            _titleColor = newValue
            applyGlobalAppearance()
        }
    }

    private init() {
    }

    func applyGlobalAppearance() {
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = backgroundColor
            appearance.titleTextAttributes = [.foregroundColor: titleColor]
            appearance.largeTitleTextAttributes = [.foregroundColor: titleColor]

            UINavigationBar.appearance().standardAppearance = appearance
            UINavigationBar.appearance().compactAppearance = appearance
            UINavigationBar.appearance().scrollEdgeAppearance = appearance

            if #available(iOS 15.0, *) {
                UINavigationBar.appearance().compactScrollEdgeAppearance = appearance
            }
        } else {
            UINavigationBar.appearance().barTintColor = backgroundColor
            UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: titleColor]
            UINavigationBar.appearance().isTranslucent = false
        }

        UINavigationBar.appearance().tintColor = tintColor
    }

    func setDefaultAppearance() {
        backgroundColor = .systemBlue
        tintColor = .white
        titleColor = .white
        applyGlobalAppearance()
    }

    func setCustomAppearance(backgroundColor: UIColor, tintColor: UIColor, titleColor: UIColor) {
        self.backgroundColor = backgroundColor
        self.tintColor = tintColor
        self.titleColor = titleColor
        applyGlobalAppearance()
    }
}
