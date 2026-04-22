//
//  UserReloginViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 23/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit
import Intercom

class UserReloginViewController: UIViewController {
    
    @IBOutlet weak var pinEmpty1: UIImageView!
    @IBOutlet weak var pinEmpty2: UIImageView!
    @IBOutlet weak var pinEmpty3: UIImageView!
    @IBOutlet weak var pinEmpty4: UIImageView!
    
    @IBOutlet weak var pinFull1: UIImageView!
    @IBOutlet weak var pinFull2: UIImageView!
    @IBOutlet weak var pinFull3: UIImageView!
    @IBOutlet weak var pinFull4: UIImageView!
    
    @IBOutlet weak var pinSelected1: UIImageView!
    @IBOutlet weak var pinSelected2: UIImageView!
    @IBOutlet weak var pinSelected3: UIImageView!
    @IBOutlet weak var pinSelected4: UIImageView!
    
    @IBOutlet weak var createPin: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var loginConstraint: NSLayoutConstraint!
    @IBOutlet weak var viewHelpConstraint: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    
    var apiPurposeArray: [String] = []
    var statusArray: [String] = []
    var apiAmountArray: [String] = []
    var apiLoanStart: [String] = []
    var apiLoanEnd: [String] = []
    var apiMonthlyRepayment: [String] = []
    var apiTotalRepayment: [String] = []
    
    var defaults = UserDefaults.standard
    var pin = ""
    var companyId = ""
    var company = ""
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
        defaults.set(profileImageStore, forKey: "ProfilePicture")
        createPin.becomeFirstResponder()
        createPin.tintColor = .clear
        loginButton.backgroundColor = .gray
        loginButton.isEnabled = false
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.view.addGestureRecognizer(tap)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Intercom.reset()
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        viewHelpConstraint.isUserInteractionEnabled = false
        createPin.text = ""
        company = defaults.string(forKey: "Company")!
        staffId = defaults.string(forKey: "StaffId")!
        lastName = defaults.string(forKey: "LastName")!
        companyId = defaults.string(forKey: "CompanyId")!
        createPin.addTarget(self, action: #selector(self.textPinSetter), for: .editingChanged)
        
        pinEmpty1.isHidden = false
        pinEmpty2.isHidden = false
        pinEmpty3.isHidden = false
        pinEmpty4.isHidden = false
        pinSelected1.isHidden = false
        pinSelected2.isHidden = true
        pinSelected3.isHidden = true
        pinSelected4.isHidden = true
        pinFull1.isHidden = true
        pinFull2.isHidden = true
        pinFull3.isHidden = true
        pinFull4.isHidden = true
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func dismissKeyboard() {
        self.view.endEditing(false)
        self.resignFirstResponder()
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = .zero
            loginConstraint.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 100, right: 0)
            loginConstraint.constant = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    func textPinSetter() {
        let length = createPin.text!
        if length.characters.count == 0 {
            pinEmpty1.isHidden = false
            pinEmpty2.isHidden = false
            pinEmpty3.isHidden = false
            pinEmpty4.isHidden = false
            pinSelected1.isHidden = false
            pinSelected2.isHidden = true
            pinSelected3.isHidden = true
            pinSelected4.isHidden = true
            pinFull1.isHidden = true
            pinFull2.isHidden = true
            pinFull3.isHidden = true
            pinFull4.isHidden = true
            loginButton.backgroundColor = .gray
            loginButton.isEnabled = false
        } else if length.characters.count == 1 {
            pinEmpty1.isHidden = true
            pinEmpty2.isHidden = false
            pinEmpty3.isHidden = false
            pinEmpty4.isHidden = false
            pinSelected1.isHidden = true
            pinSelected2.isHidden = false
            pinSelected3.isHidden = true
            pinSelected4.isHidden = true
            pinFull1.isHidden = false
            pinFull2.isHidden = true
            pinFull3.isHidden = true
            pinFull4.isHidden = true
            loginButton.backgroundColor = .gray
            loginButton.isEnabled = false
        } else if length.characters.count == 2 {
            pinEmpty1.isHidden = true
            pinEmpty2.isHidden = true
            pinEmpty3.isHidden = false
            pinEmpty4.isHidden = false
            pinSelected1.isHidden = true
            pinSelected2.isHidden = true
            pinSelected3.isHidden = false
            pinSelected4.isHidden = true
            pinFull1.isHidden = false
            pinFull2.isHidden = false
            pinFull3.isHidden = true
            pinFull4.isHidden = true
            loginButton.backgroundColor = .gray
            loginButton.isEnabled = false
        } else if length.characters.count == 3 {
            pinEmpty1.isHidden = true
            pinEmpty2.isHidden = true
            pinEmpty3.isHidden = true
            pinEmpty4.isHidden = false
            pinSelected1.isHidden = true
            pinSelected2.isHidden = true
            pinSelected3.isHidden = true
            pinSelected4.isHidden = false
            pinFull1.isHidden = false
            pinFull2.isHidden = false
            pinFull3.isHidden = false
            pinFull4.isHidden = true
            loginButton.backgroundColor = .gray
            loginButton.isEnabled = false
        } else if length.characters.count == 4 {
            pinEmpty1.isHidden = true
            pinEmpty2.isHidden = true
            pinEmpty3.isHidden = true
            pinEmpty4.isHidden = true
            pinSelected1.isHidden = true
            pinSelected2.isHidden = true
            pinSelected3.isHidden = true
            pinSelected4.isHidden = true
            pinFull1.isHidden = false
            pinFull2.isHidden = false
            pinFull3.isHidden = false
            pinFull4.isHidden = false
            loginButton.backgroundColor = UIColor(red: 0.86, green: 0.22, blue: 0.12, alpha: 1.0)
            loginButton.isEnabled = true
            self.view.endEditing(true)
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == createPin {
            if createPin.text!.characters.count != 4 {
                pinEmpty1.isHidden = false
                pinEmpty2.isHidden = false
                pinEmpty3.isHidden = false
                pinEmpty4.isHidden = false
                pinSelected1.isHidden = false
                pinSelected2.isHidden = true
                pinSelected3.isHidden = true
                pinSelected4.isHidden = true
                pinFull1.isHidden = true
                pinFull2.isHidden = true
                pinFull3.isHidden = true
                pinFull4.isHidden = true
                createPin.clearsOnBeginEditing = true
            } else {
                createPin.clearsOnBeginEditing = false
            }
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == createPin {
            if createPin.text!.characters.count != 4 {
                createPin.text = ""
                createPin.clearsOnBeginEditing = true
            }
            if createPin.text!.characters.count != 0 {
                pinSelected1.isHidden = true
            }
            if createPin.text!.characters.count == 4 {
                createPin.clearsOnBeginEditing = false
            }
        }
    }
    
    @IBAction func login(_ sender: UIButton) {
        pin = createPin.text!
        if pin.characters.count != 4 {
            self.displayAlertMessage(userInput: "Pin Must Be 4 Digits")
            return
        } else if pin != defaults.string(forKey: "Pin") {
            self.displayAlertMessage(userInput: "Pin is Incorrect")
            return
        }
        getLoanHistory()
    }
    
    func getLoanHistory() {
        startSpinner(viewController: self, button: loginButton)
        let scriptUrl = "\(endPoint)/admin/cashrequests"
        let urlWithParams = scriptUrl + "/company/\(companyId)/staff/\(staffId)"
        let myUrl = NSURL(string: urlWithParams)
        let request = NSMutableURLRequest(url: myUrl! as URL)
        request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
            if error != nil {
                DispatchQueue.main.async() {
                    stopSpinner(button: self.loginButton)
                    self.displayAlertMessage(userInput: "Please Check Internet Connectivity")
                }
                return
            }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        if let convertedIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            if let loanData = convertedIntoDict["data"] as? [[String: AnyObject]] {
                                self.apiPurposeArray.removeAll()
                                self.statusArray.removeAll()
                                self.apiAmountArray.removeAll()
                                self.apiLoanStart.removeAll()
                                self.apiLoanEnd.removeAll()
                                self.apiMonthlyRepayment.removeAll()
                                self.apiTotalRepayment.removeAll()
                                for values in loanData {
                                    if let purpose = values["loan_purpose"] as? String {
                                        self.apiPurposeArray.insert(purpose, at: 0)
                                    }
                                    if let status = values["approval_status"] as? String {
                                        self.statusArray.insert(status, at: 0)
                                    }
                                    if let amount = values["amount"] as? String {
                                        self.apiAmountArray.insert(amount, at: 0)
                                    }
                                    if let loanStart = values["loan_start_month"] as? String {
                                        self.apiLoanStart.insert(loanStart, at: 0)
                                    }
                                    if let loanEnd = values["loan_end_month"] as? String {
                                        self.apiLoanEnd.insert(loanEnd, at: 0)
                                    }
                                    if let mRepay = values["monthly_repayment"] as? String {
                                        self.apiMonthlyRepayment.insert(mRepay, at: 0)
                                    }
                                    if let tRepay = values["total_repayment"] as? String {
                                        self.apiTotalRepayment.insert(tRepay, at: 0)
                                    }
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
                                self.performSegue(withIdentifier: "reloginToHome", sender: self)
                            }
                        }
                    } catch {
                        // Handle parsing error
                    }
                case 404:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.loginButton)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.loginButton)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.loginButton)
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    let alertLabel = UILabel()
    let xButton = UIButton()
    
    func displayAlertMessage(userInput: String) {
        alertLabel.alpha = 1.0
        alertLabel.frame = CGRect(x: 0, y: UIApplication.shared.statusBarFrame.height, width: view.frame.size.width, height: 45)
        alertLabel.backgroundColor = .red
        alertLabel.text = userInput
        alertLabel.textAlignment = .center
        alertLabel.textColor = .white
        alertLabel.font = UIFont(name: "Quicksand-Regular", size: 15.0)
        
        xButton.isHidden = false
        xButton.center = alertLabel.center
        xButton.frame = CGRect(x: 0, y: UIApplication.shared.statusBarFrame.height, width: view.frame.size.width - 10, height: alertLabel.frame.size.height)
        xButton.contentHorizontalAlignment = .right
        xButton.addTarget(self, action: #selector(self.xButtonAction), for: .touchUpInside)
        xButton.setTitle("X", for: .normal)
        xButton.titleLabel?.font = UIFont(name: "Quicksand-Bold", size: 15.0)
        
        self.view.addSubview(alertLabel)
        self.view.addSubview(xButton)
    }
    
    func xButtonAction() {
        UIView.animate(withDuration: 0.5, animations: {
            self.alertLabel.alpha = 0.0
        })
        xButton.isHidden = true
    }
}
