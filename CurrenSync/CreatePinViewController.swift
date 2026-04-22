//
//  CreatePinViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 16/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit
import Intercom

class CreatePinViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var doneButton: UIButton!
    @IBOutlet weak var createPin: PinTextField!
    
    @IBOutlet weak var pinEmpty1: UIImageView!
    @IBOutlet weak var pinEmpty2: UIImageView!
    @IBOutlet weak var pinEmpty3: UIImageView!
    @IBOutlet weak var pinEmpty4: UIImageView!
    
    @IBOutlet weak var pinSelected1: UIImageView!
    @IBOutlet weak var pinSelected2: UIImageView!
    @IBOutlet weak var pinSelected3: UIImageView!
    @IBOutlet weak var pinSelected4: UIImageView!
    
    @IBOutlet weak var pinFull1: UIImageView!
    @IBOutlet weak var pinFull2: UIImageView!
    @IBOutlet weak var pinFull3: UIImageView!
    @IBOutlet weak var pinFull4: UIImageView!
    
    @IBOutlet weak var doneConstraint: NSLayoutConstraint!
    @IBOutlet weak var viewConstraintHelp: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var imageCheck: UIImageView!
    
    var apiPurposeArray : [String] = []
    var statusArray: [String] = []
    var apiAmountArray : [String] = []
    var apiLoanStart : [String] = []
    var apiLoanEnd : [String] = []
    var apiMonthlyRepayment : [String] = []
    var apiTotalRepayment : [String] = []
    
    var keyboardHeight : CGFloat = 0.0
    var defaults = UserDefaults.standard
    
    var pin = ""
    var company = ""
    var companyId = ""
    var staffId = ""
    var lastName = ""
    var profileImageStore = ""
    var tokenType = ""
    var accessToken = ""
    var urlPicture = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        urlPicture = defaults.string(forKey: "UrlProfilePicture")!
        tokenType = defaults.string(forKey: "TokenType")!
        accessToken = defaults.string(forKey: "TokenAccess")!
        profileImageStore = "Profile-2.png"
        defaults.set(profileImageStore, forKey:"ProfilePicture")
        doneButton.backgroundColor = UIColor.gray
        doneButton.isEnabled = false
        createPin.becomeFirstResponder()
        createPin.tintColor = UIColor.clear
        createPin.textColor = UIColor.clear
        let tap : UITapGestureRecognizer = UITapGestureRecognizer(target: self,action: #selector(CreatePinViewController.dismissKeyboard))
        self.view.addGestureRecognizer(tap)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        companyId = defaults.string(forKey: "CompanyId")!
        company = defaults.string(forKey: "Company")!
        staffId = defaults.string(forKey: "StaffId")!
        lastName = defaults.string(forKey: "LastName")!
        viewConstraintHelp.isUserInteractionEnabled = false
        self.extendedLayoutIncludesOpaqueBars = true
        self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let navBar = self.navigationController?.navigationBar
        navBar?.barTintColor = UIColor(red:0.86, green:0.22, blue:0.12, alpha:1.0)
        navBar?.tintColor = UIColor.white
        navBar?.isTranslucent = false
        navBar?.titleTextAttributes = [NSForegroundColorAttributeName : UIColor.white]
        createPin.text = ""
        createPin.addTarget(self, action: #selector(CreatePinViewController.textPinSetter), for: .editingChanged)
        pinEmpty1.isHidden = false; pinEmpty2.isHidden = false; pinEmpty3.isHidden = false; pinEmpty4.isHidden = false
        pinSelected1.isHidden = false; pinSelected2.isHidden = true; pinSelected3.isHidden = true; pinSelected4.isHidden = true
        pinFull1.isHidden = true; pinFull2.isHidden = true; pinFull3.isHidden = true; pinFull4.isHidden = true
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(CreatePinViewController.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(CreatePinViewController.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func dismissKeyboard(){ self.view.endEditing(false); createPin.resignFirstResponder() }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        if notification.name == Notification.Name.UIKeyboardWillHide { scrollView.contentInset = UIEdgeInsets.zero; doneConstraint.constant = 0 }
        else { scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0); doneConstraint.constant = keyboardViewEndFrame.height }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    func textPinSetter(){
        let length = createPin.text!
        if length.characters.count == 0 {
            pinEmpty1.isHidden = false; pinEmpty2.isHidden = false; pinEmpty3.isHidden = false; pinEmpty4.isHidden = false
            pinSelected1.isHidden = false; pinSelected2.isHidden = true; pinSelected3.isHidden = true; pinSelected4.isHidden = true
            pinFull1.isHidden = true; pinFull2.isHidden  = true; pinFull3.isHidden = true; pinFull4.isHidden = true
            doneButton.backgroundColor = UIColor.gray; doneButton.isEnabled = false
        }
        else if length.characters.count == 1 {
            pinEmpty1.isHidden = true; pinEmpty2.isHidden = false; pinEmpty3.isHidden = false; pinEmpty4.isHidden = false
            pinSelected1.isHidden = true; pinSelected2.isHidden = false; pinSelected3.isHidden = true; pinSelected4.isHidden = true
            pinFull1.isHidden = false; pinFull2.isHidden = true; pinFull3.isHidden = true; pinFull4.isHidden = true
            doneButton.backgroundColor = UIColor.gray; doneButton.isEnabled = false
        }
        else if length.characters.count == 2 {
            pinEmpty1.isHidden = true; pinEmpty2.isHidden = true; pinEmpty3.isHidden = false; pinEmpty4.isHidden = false
            pinSelected1.isHidden = true; pinSelected2.isHidden = true; pinSelected3.isHidden = false; pinSelected4.isHidden = true
            pinFull1.isHidden = false; pinFull2.isHidden = false; pinFull3.isHidden = true; pinFull4.isHidden = true
            doneButton.backgroundColor = UIColor.gray; doneButton.isEnabled = false
        }
        else if length.characters.count == 3 {
            pinEmpty1.isHidden = true; pinEmpty2.isHidden = true; pinEmpty3.isHidden = true; pinEmpty4.isHidden = false
            pinSelected1.isHidden = true; pinSelected2.isHidden = true; pinSelected3.isHidden = true; pinSelected4.isHidden = false
            pinFull1.isHidden = false; pinFull2.isHidden = false; pinFull3.isHidden = false; pinFull4.isHidden = true
            doneButton.backgroundColor = UIColor.gray; doneButton.isEnabled = false
        }
        else if length.characters.count == 4 {
            pinEmpty1.isHidden = true; pinEmpty2.isHidden = true; pinEmpty3.isHidden = true; pinEmpty4.isHidden = true
            pinSelected1.isHidden = true; pinSelected2.isHidden = true; pinSelected3.isHidden = true; pinSelected4.isHidden = true
            pinFull1.isHidden = false; pinFull2.isHidden = false; pinFull3.isHidden = false; pinFull4.isHidden = false
            doneButton.backgroundColor = UIColor(red:0.86, green:0.22, blue:0.12, alpha:1.0); doneButton.isEnabled = true
            createPin.resignFirstResponder()
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == createPin {
            if createPin.text!.characters.count != 4 {
                pinEmpty1.isHidden = false; pinEmpty2.isHidden = false; pinEmpty3.isHidden = false; pinEmpty4.isHidden = false
                pinSelected1.isHidden = false; pinSelected2.isHidden = true; pinSelected3.isHidden = true; pinSelected4.isHidden = true
                pinFull1.isHidden = true; pinFull2.isHidden = true; pinFull3.isHidden = true; pinFull4.isHidden = true
                createPin.clearsOnBeginEditing = true
            }
            else if createPin.text!.characters.count == 4 {
                createPin.clearsOnBeginEditing = false
                doneButton.backgroundColor = UIColor(red:0.86, green:0.22, blue:0.12, alpha:1.0); doneButton.isEnabled = true
            }
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == createPin {
            if createPin.text!.characters.count != 4 { createPin.text = ""; createPin.clearsOnBeginEditing = true }
            if createPin.text!.characters.count != 0 { pinSelected1.isHidden = true }
            if createPin.text!.characters.count == 4 { createPin.clearsOnBeginEditing = false }
        }
    }
    
    @IBAction func done(_ sender: UIButton) {
        pin = createPin.text!
        if pin.characters.count != 4 { displayAlertMessage(userInput: "Pin Must Be 4 Digits"); return }
        getLoanHistory()
    }
    
    func getLoanHistory (){
        startSpinner(viewController: self, button: doneButton)
        let scriptUrl = "\(endPoint)/admin/cashrequests"
        let urlWithParams = scriptUrl + "/company/\(companyId)/staff/\(staffId)"
        let myUrl = NSURL(string: urlWithParams)
        let request = NSMutableURLRequest(url:myUrl! as URL)
        request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let task = URLSession.shared.dataTask(with: request as URLRequest){ (data, response, error) in
            if error != nil { DispatchQueue.main.async(){ stopSpinner(button: self.doneButton); self.displayAlertMessage(userInput: "Please Check Internet Connectivity") }; return }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        if let convertedIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String:AnyObject] {
                            if let loanData = convertedIntoDict["data"] as? [[String: AnyObject]] {
                                self.apiPurposeArray.removeAll(); self.statusArray.removeAll(); self.apiAmountArray.removeAll()
                                self.apiLoanStart.removeAll(); self.apiLoanEnd.removeAll(); self.apiMonthlyRepayment.removeAll(); self.apiTotalRepayment.removeAll()
                                for values in loanData {
                                    if let purpose = values["loan_purpose"] as? String { self.apiPurposeArray.insert(purpose,at:0) }
                                    if let status = values["approval_status"] as? String { self.statusArray.insert(status,at:0) }
                                    if let amount = values["amount"] as? String { self.apiAmountArray.insert(amount,at:0) }
                                    if let loanStart = values["loan_start_month"] as? String { self.apiLoanStart.insert(loanStart,at:0) }
                                    if let loanEnd = values["loan_end_month"] as? String { self.apiLoanEnd.insert(loanEnd,at:0) }
                                    if let mRepay = values["monthly_repayment"] as? String { self.apiMonthlyRepayment.insert(mRepay,at:0) }
                                    if let tRepay = values["total_repayment"] as? String { self.apiTotalRepayment.insert(tRepay,at:0) }
                                }
                            }
                            DispatchQueue.main.async() { () -> Void in
                                self.defaults.set(self.apiPurposeArray, forKey: "LoanPurpose")
                                self.defaults.set(self.statusArray, forKey: "LoanStatuses")
                                self.defaults.set(self.apiAmountArray, forKey: "LoanAmount")
                                self.defaults.set(self.apiLoanStart, forKey: "LoanStart")
                                self.defaults.set(self.apiLoanEnd, forKey: "LoanEnd")
                                self.defaults.set(self.apiMonthlyRepayment, forKey: "LoanMonthlyRepayment")
                                self.defaults.set(self.apiTotalRepayment, forKey: "LoanTotalRepayment")
                                self.pinUpdate()
                            }
                        }
                    } catch { }
                case 404:
                    DispatchQueue.main.async(){
                        stopSpinner(button: self.doneButton)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async(){
                        stopSpinner(button: self.doneButton)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default: DispatchQueue.main.async(){ stopSpinner(button: self.doneButton); self.displayAlertMessage(userInput: "An Error Occured Please Try Again") }
                }
            }
        }
        task.resume()
    }
    
    func pinUpdate(){
        let url = NSURL(string: "\(endPoint)/admin/create-pin")
        let session = URLSession.shared; let request = NSMutableURLRequest(url: url! as URL); request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let paramString = "companyName=\(company)&lastName=\(lastName)&pin=\(pin)&staffId=\(staffId)"
        request.httpBody = paramString.data(using: String.Encoding.utf8)
        let task = session.dataTask(with: request as URLRequest) {(data, response, error) in
            if error != nil { DispatchQueue.main.async(){ stopSpinner(button: self.doneButton); self.displayAlertMessage(userInput: "Please Check Internet Connectivity") }; return }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    DispatchQueue.main.async() { () -> Void in
                        stopSpinner(button: self.doneButton); self.defaults.set(self.pin, forKey: "Pin")
                        self.performSegue(withIdentifier: "home", sender: self)
                    }
                case 404:
                    DispatchQueue.main.async(){
                        stopSpinner(button: self.doneButton)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async(){
                        stopSpinner(button: self.doneButton)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default: DispatchQueue.main.async(){ stopSpinner(button: self.doneButton); self.displayAlertMessage(userInput: "An Error Occured Please Try Again") }
                }
            }
        }
        task.resume()
    }
    
    func displayAlertMessage(userInput:String){
        let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
