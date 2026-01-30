//
//  ToastView.swift
//  CD-BANK
//
//  Created by Amrendra Roy on 02/08/23.
//

import UIKit

class Toast {
    
    static func showToast(message toastMessage: String, duration: TimeInterval = 2) {
        //View to blur bg and stopping user interaction
        let bgView = UIView(frame: UIScreen.main.bounds)
        bgView.backgroundColor = UIColor.clear
        bgView.tag = 555
        
        //Label For showing toast text
        let lblMessage = ToastLabel()
        lblMessage.numberOfLines = 0
        lblMessage.lineBreakMode = .byWordWrapping
        lblMessage.textColor = .white
        lblMessage.backgroundColor = UIColor(white: 0.1, alpha: 0.9)
        lblMessage.textAlignment = .center
        lblMessage.font = UIFont.systemFont(ofSize: 13)
        lblMessage.text = toastMessage
        
        //calculating toast label frame as per message content
        let maxSizeTitle : CGSize = CGSize(width: UIScreen.main.bounds.width-16, height: UIScreen.main.bounds.height)
        var expectedSizeTitle : CGSize = lblMessage.sizeThatFits(maxSizeTitle)
        // UILabel can return a size larger than the max size when the number of lines is 1
        expectedSizeTitle = CGSize(width:maxSizeTitle.width.getminimum(value2:expectedSizeTitle.width), height: maxSizeTitle.height.getminimum(value2:expectedSizeTitle.height))
        lblMessage.frame = CGRect(x:((UIScreen.main.bounds.width)/2) - ((expectedSizeTitle.width + 40)/2) , y: UIScreen.main.bounds.height - 80 - ((expectedSizeTitle.height+16)/2), width: expectedSizeTitle.width + 40, height: expectedSizeTitle.height + 16)
        lblMessage.layer.cornerRadius = lblMessage.frame.height/2 + 1
        lblMessage.layer.masksToBounds = true
        lblMessage.padding = UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        bgView.addSubview(lblMessage)
        UIApplication.shared.windows.filter({$0.isKeyWindow}).first?.subviews.last?.addSubview(bgView)
        
        lblMessage.alpha = 0
        
        UIView.animateKeyframes(withDuration:0.3 , delay: 0, options: [] , animations: {
            lblMessage.alpha = 1
        }, completion: {
            sucess in
            UIView.animate(withDuration:0.3, delay: duration, options: [] , animations: {
                lblMessage.alpha = 0
                bgView.alpha = 0
            }, completion: { sucess in
                bgView.removeFromSuperview()
            })
        })
    }
    
    
    
}

fileprivate class ToastLabel: UILabel {
    private struct AssociatedKeys {
        static var padding = UIEdgeInsets()
    }
    
    var padding: UIEdgeInsets? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.padding) as? UIEdgeInsets
        }
        set {
            if let newValue = newValue {
                objc_setAssociatedObject(self, &AssociatedKeys.padding, newValue, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
    }
    
    override open func draw(_ rect: CGRect) {
        if let insets = padding {
            self.drawText(in: rect.inset(by: insets))
        } else {
            self.drawText(in: rect)
        }
    }
    
    override open var intrinsicContentSize: CGSize {
        get {
            var contentSize = super.intrinsicContentSize
            if let insets = padding {
                contentSize.height += insets.top + insets.bottom
                contentSize.width += insets.left + insets.right
            }
            return contentSize
        }
    }
}

fileprivate extension CGFloat {
    func getminimum(value2: CGFloat) -> CGFloat {
        if self < value2 {
            return self
        } else {
            return value2
        }
    }
}
