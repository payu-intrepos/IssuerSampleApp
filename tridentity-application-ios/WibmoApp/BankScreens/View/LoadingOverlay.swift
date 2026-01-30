//
//  LoadingOverlay.swift
//  TridentitySDK
//
//  Created by Amrendra Roy on 02/01/24.
//

import UIKit

@IBDesignable
class LoadingOverlay: UIView {
    
    @IBOutlet private var indicator: UIActivityIndicatorView!
    @IBOutlet private var customLoaderImageView: UIImageView!
    @IBOutlet private var messageLabel: UILabel!
    @IBOutlet private var backgroundOpaqueView: UIView!
    @IBOutlet private weak var mainView: UIView!
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        mainView = loadViewFromNib()
        mainView.frame = bounds
        mainView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        mainView.translatesAutoresizingMaskIntoConstraints = true
        
        backgroundColor = .clear
        backgroundOpaqueView.backgroundColor = .clear
        self.layer.name = "ClientOverlayLoadingLayer"
        addSubview(mainView)
    }
    
    private func loadViewFromNib() -> UIView {
        let nib = UINib(nibName: String(describing: type(of: self)), bundle: nil)
        let nibView = nib.instantiate(withOwner: self, options: nil).first as! UIView
        return nibView
    }
    
    func show() {
        DispatchQueue.main.async { [weak self] in
            guard let weakSelf = self else { return }
            if weakSelf.loadingOverlayView() == nil {
                weakSelf.displayLoaderIndicatorImage()
            }
        }
    }
    
    func hide() {
        DispatchQueue.main.async { [weak self] in
            guard let weakSelf = self else { return }
            weakSelf.indicator.stopAnimating()
            weakSelf.removeFromSuperview()
        }
    }
    
    private func displayLoaderIndicatorImage() {
        guard let window = UIApplication.shared.windows.filter({$0.isKeyWindow}).first else {
            return
        }
        self.frame = window.frame
        window.addSubview(self)
        indicator.startAnimating()
        customLoaderImageView.isHidden = true
    }
        
    private func loadingOverlayView() -> UIView? {
        guard let window = UIApplication.shared.windows.filter({$0.isKeyWindow}).first else {
            return nil
        }
        let overlayView = window.subviews.filter { view in
            view.layer.name == "ClientOverlayLoadingLayer"
        }
        return overlayView.first
    }
}
