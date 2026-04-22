//
//  ForgotPinViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 25/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class ForgotPinViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var completeConstraint: NSLayoutConstraint!
    @IBOutlet weak var scrollView: UIScrollView!
    
    @IBOutlet weak var bvnField: UITextField!
    @IBOutlet weak var dobField: UITextField!
    
    @IBOutlet weak var proceedButton: UIButton!
    
    let defaults = UserDefaults.standard
    
    var bvn = ""
    var dob = ""
    
    var serverBvn = ""
    var serverDob = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        serverBvn = defaults.string(forKey: "BVN")!
        serverDob = defaults.string(forKey: "BVNDOB")!
        
        bvnField.delegate = self
        dobField.delegate = self
        
        bvnField.addTarget(self, action: #selector(self.textFieldDidChange), for: UIControlEvents.editingChanged)
        dobField.addTarget(self, action: #selector(self.textFieldDidChange), for: UIControlEvents.editingChanged)
        
        let toolBar = UIToolbar()
        toolBar.barStyle = UIBarStyle.default
        toolBar.isTranslucent = true
        toolBar.backgroundColor = UIColor.white
        toolBar.tintColor = UIColor.black
        toolBar.sizeToFit()
        
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonSystemItem.flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: UIBarButtonItemStyle.plain, target: self, action: #selector(self.dismissKeyboard))
        
        toolBar.setItems([spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        
        let datePickerView:UIDatePicker = UIDatePicker()
        datePickerView.datePickerMode = UIDatePickerMode.date
        dobField.inputView = datePickerView
        dobField.inputAccessoryView = toolBar
        datePickerView.addTarget(self, action: #selector(self.datePickerValueChanged), for: UIControlEvents.valueChanged)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func dismissKeyboard() {
        self.view.endEditing(true)
    }
    
    func datePickerValueChanged(sender:UIDatePicker) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM-dd-yyyy"
        dobField.text = dateFormatter.string(from: sender.date)
        buttonEnabler()
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = UIEdgeInsets.zero
            completeConstraint.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0)
            completeConstraint.constant = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    func textFieldDidChange(textField: UITextField) {
        buttonEnabler()
    }
    
    func buttonEnabler() {
        if bvnField.text?.characters.count == 11 && dobField.text != "" {
            proceedButton.isEnabled = true
            proceedButton.backgroundColor = UIColor(red:0.00, green:0.31, blue:0.44, alpha:1.0)
        } else {
            proceedButton.isEnabled = false
            proceedButton.backgroundColor = UIColor.gray
        }
    }
    
    @IBAction func proceed(_ sender: UIButton) {
        bvn = bvnField.text!
        dob = dobField.text!
        
        if bvn != serverBvn || dob != serverDob {
            displayAlertMessage(userInput: "Details Do Not Match Our Records. Please Contact CurrenSync Support.")
            return
        }
        
        self.view.endEditing(true)
        self.performSegue(withIdentifier: "forgotToCreatePin", sender: self)
    }
    
    @IBAction func back(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    func displayAlertMessage(userInput:String){
        let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
