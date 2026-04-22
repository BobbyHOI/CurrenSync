//
//  AccountViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 25/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class AccountViewController: UIViewController, UITextFieldDelegate, UIPickerViewDelegate, UIPickerViewDataSource {
    
    @IBOutlet weak var completeConstraint: NSLayoutConstraint!
    @IBOutlet weak var confirmButton: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    
    let defaults = UserDefaults.standard
    
    @IBOutlet weak var bank: UITextField!
    @IBOutlet weak var account: UITextField!
    
    var apiPurposeArray: [String] = []
    var statusArray: [String] = []
    var apiAmountArray: [String] = []
    var apiLoanStart: [String] = []
    var apiLoanEnd: [String] = []
    var apiMonthlyRepayment: [String] = []
    var apiTotalRepayment: [String] = []
    
    var monthly = 0.0
    var money = 0.0
    var moneyRepay = 0.0
    var tenior = 0
    var amountRequestedString = ""
    var purposeSelected = ""
    var bankNameSelected = ""
    var bankAccountTyped = ""
    
    var staffId = ""
    var lastName = ""
    var companySelected = ""
    var companyId = ""
    var bvn = ""
    
    let bankSelector = UIPickerView()
    var bankList: [String] = []
    
    var tokenType = ""
    var accessToken = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        bank.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        account.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        
        tokenType = defaults.string(forKey: "TokenType")!
        accessToken = defaults.string(forKey: "TokenAccess")!
        companyId = defaults.string(forKey: "CompanyId")!
        staffId = defaults.string(forKey: "StaffId")!
        lastName = defaults.string(forKey: "LastName")!
        companySelected = defaults.string(forKey: "Company")!
        bankList = defaults.stringArray(forKey: "Banks")! ?? []
        
        bank.text = defaults.string(forKey: "BankName")
        account.text = defaults.string(forKey: "BankAccountNo")
        bvn = defaults.string(forKey: "BVN") ?? ""
        
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        toolBar.backgroundColor = .white
        toolBar.tintColor = .black
        toolBar.sizeToFit()
        
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(self.dismissKeyboard))
        
        toolBar.setItems([spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.view.addGestureRecognizer(tap)
        
        bankSelector.delegate = self
        bankSelector.dataSource = self
        bankSelector.backgroundColor = .white
        
        self.bank.inputView = bankSelector
        self.bank.inputAccessoryView = toolBar
        
        // Setting Label For TextField That Is Not Empty
        notEmptytextFieldLabel(textField: bank)
        notEmptytextFieldLabel(textField: account)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if bank.text == "" || account.text == "" {
            confirmButton.isEnabled = false
            confirmButton.backgroundColor = .gray
        }
        
        self.extendedLayoutIncludesOpaqueBars = true
        self.automaticallyAdjustsScrollViewInsets = false
        self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        
        let navBar = self.navigationController?.navigationBar
        self.navigationItem.title = "Bank Information"
        navBar?.barTintColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        navBar?.tintColor = .white
        navBar?.isTranslucent = false
        navBar?.titleTextAttributes = [NSForegroundColorAttributeName: UIColor.white]
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func buttonEnabler(textField: UITextField) {
        if self.account.text?.characters.count == 10 && self.bank.text != "" {
            confirmButton.isEnabled = true
            confirmButton.backgroundColor = UIColor(red: 0.00, green: 0.31, blue: 0.44, alpha: 1.0)
        } else {
            confirmButton.isEnabled = false
            confirmButton.backgroundColor = .gray
        }
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = .zero
            completeConstraint.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0)
            completeConstraint.constant = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    func notEmptytextFieldLabel(textField: UITextField) {
        if let text = textField.text, !text.isEmpty {
            floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        }
    }
    
    func dismissKeyboard() {
        self.view.endEditing(true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        textFieldIdentifierScrollView(scrollView: scrollView, textField: textField)
        
        if textField == bank {
            pickerViewFirstSelection(pickerView: bankSelector)
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        hideTextFieldIdentifier(textField: textField)
    }
    
    func pickerViewFirstSelection(pickerView: UIPickerView) {
        pickerView.selectRow(0, inComponent: 0, animated: true)
        self.pickerView(pickerView, didSelectRow: 0, inComponent: 0)
    }
    
    // PICKER VIEW
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return bankList.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return bankList[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        self.bank.text = bankList[row]
    }
    
    @IBAction func loanRequest(_ sender: UIButton) {
        bankNameSelected = bank.text!
        bankAccountTyped = account.text!
        
        if bankNameSelected.isEmpty || bankAccountTyped.isEmpty {
            self.displayAlertMessage(userInput: "All Text Fields Required")
            return
        } else if bankAccountTyped.characters.count != 10 {
            self.displayAlertMessage(userInput: "Bank Account Number is Incomplete")
            return
        }
        
        self.view.endEditing(true)
        displayLoanConfirmation()
    }
    
    func loanPost() {
        startSpinner(viewController: self, button: confirmButton)
        let url = URL(string: "\(endPoint)/admin/cashrequests")
        let request = NSMutableURLRequest(url: url!)
        request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let paramString = "oracle_no=\(staffId)&bank_name=\(bankNameSelected)&bank_account_no=\(bankAccountTyped)&repayment_duration=\(tenior)&loan_purpose=\(purposeSelected)&companyName=\(companySelected)&amount=\(money)&monthly_repayment=\(monthly)&total_repayment=\(moneyRepay)&platform=iOS&bvn=\(bvn)"
        request.httpBody = paramString.data(using: .utf8)
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
            if error != nil {
                DispatchQueue.main.async() {
                    stopSpinner(button: self.confirmButton)
                    self.displayAlertMessage(userInput: "Please Check Internet Connectivity")
                }
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 201:
                    DispatchQueue.main.async() {
                        self.defaults.set(self.bankNameSelected, forKey: "BankName")
                        self.defaults.set(self.bankAccountTyped, forKey: "BankAccountNo")
                        self.getLoanHistory()
                    }
                case 404:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.confirmButton)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.confirmButton)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.confirmButton)
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func getLoanHistory() {
        let scriptUrl = "\(endPoint)/admin/cashrequests"
        let urlWithParams = scriptUrl + "/company/\(companyId)/staff/\(staffId)"
        let myUrl = URL(string: urlWithParams)
        let request = NSMutableURLRequest(url: myUrl!)
        request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
            if error != nil {
                DispatchQueue.main.async() {
                    stopSpinner(button: self.confirmButton)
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
                                self.performSegue(withIdentifier: "accountToHome", sender: self)
                            }
                        }
                    } catch { }
                case 404:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.confirmButton)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.confirmButton)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.confirmButton)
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
        alertLabel.frame = CGRect(x: 0, y: UIApplication.shared.statusBarFrame.height + self.navigationController!.navigationBar.frame.height, width: view.frame.size.width, height: 45)
        alertLabel.backgroundColor = .red
        alertLabel.text = userInput
        alertLabel.textAlignment = .left
        alertLabel.textColor = .white
        alertLabel.font = UIFont(name: "Quicksand-Regular", size: 15.0)
        
        xButton.isHidden = false
        xButton.center = alertLabel.center
        xButton.frame = CGRect(x: 0, y: UIApplication.shared.statusBarFrame.height + self.navigationController!.navigationBar.frame.height, width: view.frame.size.width - 10, height: alertLabel.frame.size.height)
        xButton.contentHorizontalAlignment = .right
        xButton.addTarget(self, action: #selector(self.xButtonAction), for: .touchUpInside)
        xButton.backgroundColor = .clear
        xButton.setTitle("X", for: .normal)
        xButton.titleLabel?.font = UIFont(name: "Quicksand-Regular", size: 15.0)
        
        self.view.addSubview(alertLabel)
        self.view.addSubview(xButton)
    }
    
    func xButtonAction() {
        UIView.animate(withDuration: 1.5, animations: {
            self.alertLabel.alpha = 0.0
        })
        xButton.isHidden = true
    }
    
    func displayLoanConfirmation() {
        let loanConfirm = UIAlertController(title: "Payment Confirmation", message: "Please Confirm Your Loan Details \nAmount:₦ \(amountRequestedString) \nLoan Duration: \(tenior) Months\nBank Name: \(bankNameSelected)\n Bank Account Number: \(bankAccountTyped)", preferredStyle: .alert)
        
        loanConfirm.addAction(UIAlertAction(title: "ok", style: .default, handler: { action in
            self.view.endEditing(true)
            DispatchQueue.main.async {
                self.loanPost()
            }
        }))
        loanConfirm.addAction(UIAlertAction(title: "cancel", style: .default, handler: nil))
        
        self.present(loanConfirm, animated: true, completion: nil)
    }
}
