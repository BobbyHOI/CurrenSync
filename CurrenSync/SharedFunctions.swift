//
//  SharedFunctions.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 17/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit
import Foundation

func isValidEmailAddress(emailAddressString: String) -> Bool {
    var returnValue = true
    let emailRegEx = "[A-Z0-9a-z.-_]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,3}"
    do {
        let regex = try NSRegularExpression(pattern: emailRegEx)
        let nsString = emailAddressString as NSString
        let results = regex.matches(in: emailAddressString, range: NSRange(location: 0, length: nsString.length))
        if results.count == 0 {
            returnValue = false
        }
    } catch {
        returnValue = false
    }
    return returnValue
}

var active = UITextField()

extension UIViewController {
    func dissmissPickerView(_sender: UITextField) {
        active.resignFirstResponder()
    }
}

func doneButtonDisplay(viewController: UIViewController, textField: UITextField) {
    let toolBar = UIToolbar()
    toolBar.barStyle = .default
    toolBar.isTranslucent = true
    toolBar.tintColor = .white
    toolBar.sizeToFit()
    active = textField
    let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: viewController, action: #selector(viewController.dissmissPickerView(_sender:)))
    toolBar.setItems([spaceButton, doneButton], animated: false)
    toolBar.isUserInteractionEnabled = true
    textField.inputAccessoryView = toolBar
}

func donePressed(sender: UIBarButtonItem) {
    active.resignFirstResponder()
}

func displayAlertMessage(viewController: UIViewController, userInput: String) {
    let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "ok", style: .default, handler: nil))
    viewController.present(alert, animated: true, completion: nil)
}

func displayAlertMessageNavigation(viewController: UIViewController, userInput: String) {
    let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "ok", style: .default, handler: nil))
    viewController.present(alert, animated: true, completion: nil)
}

func floatingPlaceholderScroll(scrollView: UIScrollView, textField: UITextField) {
    let placeholder = UILabel(frame: CGRect(x: textField.frame.origin.x, y: textField.frame.origin.y - 7, width: textField.frame.size.width, height: 15))
    placeholder.font = UIFont(name: placeholder.font.fontName, size: 11.5)
    placeholder.textColor = UIColor(red: 0.27, green: 0.60, blue: 0.78, alpha: 1.0)
    placeholder.alpha = 0.0
    placeholder.text = textField.placeholder
    scrollView.addSubview(placeholder)
    UIView.animate(withDuration: 2, animations: {
        placeholder.alpha = 1.0
    })
    textField.placeholder = ""
}

func floatingPlaceholderView(viewController: UIViewController, textField: UITextField) {
    let placeholder = UILabel(frame: CGRect(x: textField.frame.origin.x, y: textField.frame.origin.y - 7, width: textField.frame.size.width, height: 13))
    placeholder.font = UIFont(name: placeholder.font.fontName, size: 11.5)
    placeholder.textColor = UIColor(red: 0.27, green: 0.60, blue: 0.78, alpha: 1.0)
    placeholder.alpha = 0.0
    placeholder.text = textField.placeholder
    viewController.view.addSubview(placeholder)
    UIView.animate(withDuration: 2, animations: {
        placeholder.alpha = 1.0
    })
    textField.placeholder = ""
}

class PinTextField: UITextField {
    override public func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(copy(_:)) || action == #selector(paste(_:)) || action == #selector(cut(_:)) || action == #selector(delete(_:)) || action == #selector(selectAll(_:)) || action == #selector(select(_:)) {
            return false
        }
        return true
    }
}

func floatingPlaceholderScrollViewCenter(scrollView: UIScrollView, textField: UITextField) {
    let placeholder = UILabel()
    placeholder.isHidden = false
    placeholder.frame = CGRect(x: textField.frame.origin.x, y: textField.frame.origin.y - 10, width: textField.frame.size.width, height: 13)
    placeholder.font = UIFont(name: placeholder.font.fontName, size: 11.5)
    placeholder.textColor = UIColor(red: 0.27, green: 0.60, blue: 0.78, alpha: 1.0)
    placeholder.alpha = 0.0
    placeholder.textAlignment = .center
    placeholder.text = textField.placeholder
    scrollView.addSubview(placeholder)
    UIView.animate(withDuration: 2, animations: {
        placeholder.alpha = 1.0
    })
}

func floatingPlaceholderViewCenter(viewController: UIViewController, textField: UITextField) {
    let placeholder = UILabel()
    placeholder.isHidden = false
    placeholder.frame = CGRect(x: textField.frame.origin.x, y: textField.frame.origin.y - 10, width: textField.frame.size.width, height: 13)
    placeholder.font = UIFont(name: placeholder.font.fontName, size: 11.5)
    placeholder.textColor = UIColor(red: 0.27, green: 0.60, blue: 0.78, alpha: 1.0)
    placeholder.alpha = 0.0
    placeholder.textAlignment = .center
    placeholder.text = textField.placeholder
    viewController.view.addSubview(placeholder)
    UIView.animate(withDuration: 2, animations: {
        placeholder.alpha = 1.0
    })
}

let identifier = UIView()

func textFieldIdentifier(viewController: UIViewController, textField: UITextField) {
    identifier.isHidden = false
    identifier.frame = CGRect(x: textField.frame.origin.x, y: textField.frame.origin.y + textField.frame.size.height, width: textField.frame.size.width, height: 2.5)
    identifier.backgroundColor = .red
    identifier.alpha = 0.0
    viewController.view.addSubview(identifier)
    UIView.animate(withDuration: 2, animations: {
        identifier.alpha = 1.0
    })
}

func textFieldIdentifierScrollView(scrollView: UIScrollView, textField: UITextField) {
    identifier.isHidden = false
    identifier.frame = CGRect(x: textField.frame.origin.x, y: textField.frame.origin.y + textField.frame.size.height, width: textField.frame.size.width, height: 2.5)
    identifier.backgroundColor = .red
    identifier.alpha = 0.0
    scrollView.addSubview(identifier)
    UIView.animate(withDuration: 2, animations: {
        identifier.alpha = 1.0
    })
}

func hideTextFieldIdentifier(textField: UITextField) {
    identifier.isHidden = true
}

let spinner = UIImageView()
let spinnerBack = UILabel()

func startSpinner(viewController: UIViewController, button: UIButton) {
    button.isEnabled = false
    spinnerBack.center = button.center
    spinnerBack.frame = button.frame
    spinner.frame = CGRect(x: button.frame.origin.x, y: button.frame.origin.y + 5, width: button.frame.size.width, height: button.frame.size.height - 5)
    spinner.contentMode = .scaleAspectFit
    spinnerBack.backgroundColor = button.backgroundColor
    spinner.image = UIImage(named: "spinner2.png")
    spinner.center = spinnerBack.center
    viewController.view.addSubview(spinnerBack)
    viewController.view.addSubview(spinner)
    spinner.isHidden = false
    spinnerBack.isHidden = false
    let rotation: CABasicAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
    rotation.toValue = NSNumber(value: Double.pi * 2)
    rotation.duration = 1
    rotation.isCumulative = true
    rotation.repeatCount = Float.infinity
    spinner.layer.add(rotation, forKey: "rotationAnimation")
}

func stopSpinner(button: UIButton) {
    button.isEnabled = true
    if spinner.layer.animation(forKey: "rotationAnimation") != nil {
        spinner.layer.removeAnimation(forKey: "rotationAnimation")
    }
    spinner.isHidden = true
    spinnerBack.isHidden = true
}
