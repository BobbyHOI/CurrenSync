//
//  LoanRequestViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 22/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit
import Foundation

class LoanRequestViewController: UIViewController, UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate, UIGestureRecognizerDelegate {
    
    @IBOutlet weak var purpose: UITextField!
    @IBOutlet weak var loanAmountDisplay: UILabel!
    @IBOutlet weak var loanDuration: UILabel!
    @IBOutlet weak var totalRepayment: UILabel!
    @IBOutlet weak var monthlyRepayment: UILabel!
    @IBOutlet weak var amountSlide: UISlider!
    @IBOutlet weak var durationSlide: UISlider!
    @IBOutlet weak var durationMinimum: UILabel!
    @IBOutlet weak var durationMaximum: UILabel!
    @IBOutlet weak var amountMinimum: UILabel!
    @IBOutlet weak var amountMaximum: UILabel!
    @IBOutlet weak var confirmButton: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var confirmConstraint: NSLayoutConstraint!
    
    var purposeList = defaults.stringArray(forKey: "LoanPurposes")!
    var apiPurposeArray: [String] = []
    var statusArray: [String] = []
    var apiAmountArray: [String] = []
    var apiLoanStart: [String] = []
    var apiLoanEnd: [String] = []
    var apiMonthlyRepayment: [String] = []
    var apiTotalRepayment: [String] = []
    
    var amountRequested = NSDecimalNumber()
    var amountRequestedString = ""
    var loanPurposePicker = UIPickerView()
    let step: Float = 5000
    let steps: Float = 1
    
    var amount = defaults.double(forKey: "MinAmount")
    var currentDurationD = defaults.double(forKey: "MinTenior")
    var total = 0.0
    var endMonthDay = 0.0
    let date = NSDate()
    var calender = NSCalendar.current
    let numberFomatter = NumberFormatter()
    
    var totalRepayString = ""
    var monthlyRepayString = ""
    var monthlyRepayString2 = ""
    var purposeSelected = ""
    var tenior = defaults.integer(forKey: "MinTenior")
    var staffId = defaults.string(forKey: "StaffId")!
    var companyName = defaults.string(forKey: "Company")!
    var companyId = defaults.string(forKey: "CompanyId")!
    var lastName = defaults.string(forKey: "LastName")!
    var bankName = defaults.string(forKey: "BankName")!
    var bankAccountNo = defaults.string(forKey: "BankAccountNo")!
    var bvn = defaults.string(forKey: "BVN")!
    var kinName = defaults.string(forKey: "KinName")!
    var kinPhone = defaults.string(forKey: "KinPhone")!
    var kinAddress = defaults.string(forKey: "KinAddress")!
    var kinRelationship = defaults.string(forKey: "KinRelationship")!
    var email = defaults.string(forKey: "Email")!
    var gender = defaults.string(forKey: "Sex")!
    var maritalStatus = defaults.string(forKey: "MaritalStatus")!
    var telephone = defaults.string(forKey: "Telephone")!
    var employmentDate = defaults.string(forKey: "EmploymentDate")!
    var homeAddress = defaults.string(forKey: "Address")!
    
    var monthly = 0.0
    var money = defaults.double(forKey: "MinAmount")
    var moneyRepay = 0.0
    var minimumAmount = defaults.string(forKey: "MinAmount")!
    var maximumAmount = defaults.string(forKey: "MaxAmount")!
    var tokenType = defaults.string(forKey: "TokenType")!
    var accessToken = defaults.string(forKey: "TokenAccess")!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        monthly = Double(round((totalRepay() / currentDurationD) * 100) / 100)
        let toolBar = UIToolbar()
        toolBar.barStyle = UIBarStyle.default
        toolBar.isTranslucent = true
        toolBar.backgroundColor = UIColor.white
        toolBar.tintColor = UIColor.black
        toolBar.sizeToFit()
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonSystemItem.flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: UIBarButtonItemStyle.plain, target: self, action: #selector(LoanRequestViewController.dismissKeyboard))
        toolBar.setItems([spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        let monthlyRepay = NSDecimalNumber(decimal: Decimal(totalRepay() / currentDurationD))
        amountRequested = NSDecimalNumber(decimal: Decimal(amount))
        numberFomatter.numberStyle = NumberFormatter.Style.decimal
        let monthlyRepayString = numberFomatter.string(from: monthlyRepay)!
        amountRequestedString = numberFomatter.string(from: amountRequested)!
        loanAmountDisplay.text = "Loan Amount : ₦ \(amountRequestedString)"
        loanDuration.text = "Loan Duration : \(tenior) Months"
        monthlyRepayment.text = "₦ \(monthlyRepayString)"
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        
        amountSlide.setThumbImage(UIImage(named: "currensync_thumb.png"), for: UIControlState.normal)
        amountSlide.setThumbImage(UIImage(named: "currensync_thumb2.png"), for: UIControlState.highlighted)
        amountSlide.thumbTintColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        durationSlide.thumbTintColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(LoanRequestViewController.dismissKeyboard))
        self.view.addGestureRecognizer(tap)
        loanPurposePicker.delegate = self
        loanPurposePicker.dataSource = self
        self.purpose.inputView = loanPurposePicker
        loanPurposePicker.backgroundColor = UIColor.white
        self.purpose.inputAccessoryView = toolBar
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        amountMinimum.text = "₦ \(amountFormatter(amountEnterted: minimumAmount))"
        amountMaximum.text = "₦ \(amountFormatter(amountEnterted: maximumAmount))"
        amountSlide.minimumValue = Float(defaults.integer(forKey: "MinAmount"))
        amountSlide.maximumValue = Float(defaults.integer(forKey: "MaxAmount"))
        durationSlide.minimumValue = Float(defaults.integer(forKey: "MinTenior"))
        durationSlide.maximumValue = Float(defaults.integer(forKey: "MaxTenior"))
        durationMinimum.text = "\(defaults.string(forKey: "MinTenior")!) Months"
        durationMaximum.text = "\(defaults.string(forKey: "MaxTenior")!) Months"
        self.extendedLayoutIncludesOpaqueBars = true
        self.automaticallyAdjustsScrollViewInsets = false
        self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let navBar = self.navigationController?.navigationBar
        self.navigationItem.title = "Request Loan"
        navBar?.barTintColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        navBar?.tintColor = UIColor.white
        navBar?.isTranslucent = false
        navBar?.titleTextAttributes = [NSForegroundColorAttributeName: UIColor.white]
        
        let moreButton = UIButton(type: .custom)
        moreButton.setImage(UIImage(named: "home"), for: .normal)
        moreButton.frame = CGRect(x: 0, y: 0, width: 30, height: 20)
        moreButton.imageView?.contentMode = UIViewContentMode.scaleAspectFit
        moreButton.addTarget(self, action: #selector(LoanRequestViewController.moreButtonAction), for: .touchUpInside)
        let item1 = UIBarButtonItem(customView: moreButton)
        navigationItem.setRightBarButton(item1, animated: false)
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(LoanRequestViewController.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(LoanRequestViewController.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func amountFormatter(amountEnterted: String) -> String {
        var amount = amountEnterted
        let length = amount.characters.count
        if length == 5 {
            amount.replaceSubrange(amount.index(amount.startIndex, offsetBy: 2)..<amount.index(amount.startIndex, offsetBy: 5), with: "K")
        } else if length == 6 {
            amount.replaceSubrange(amount.index(amount.startIndex, offsetBy: 3)..<amount.index(amount.startIndex, offsetBy: 6), with: "K")
        } else if length == 7 {
            let indexChecker = amount[amount.index(amount.startIndex, offsetBy: 1)]
            if indexChecker != "0" {
                amount = "\(amount[amount.index(amount.startIndex, offsetBy: 0)]).\(amount[amount.index(amount.startIndex, offsetBy: 1)])M"
            } else {
                amount.replaceSubrange(amount.index(amount.startIndex, offsetBy: 1)..<amount.index(amount.startIndex, offsetBy: 7), with: "M")
            }
        } else if length == 8 {
            let indexChecker = amount[amount.index(amount.startIndex, offsetBy: 2)]
            if indexChecker != "0" {
                amount = "\(amount[amount.index(amount.startIndex, offsetBy: 0)])\(amount[amount.index(amount.startIndex, offsetBy: 1)]).\(amount[amount.index(amount.startIndex, offsetBy: 2)])M"
            } else {
                amount.replaceSubrange(amount.index(amount.startIndex, offsetBy: 2)..<amount.index(amount.startIndex, offsetBy: 8), with: "M")
            }
        }
        return amount
    }
    
    func moreButtonAction() {
        let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "home") as! HomeViewController
        self.navigationController?.pushViewController(homeVC, animated: true)
    }
    
    func dismissKeyboard() {
        self.view.endEditing(true)
        purpose.resignFirstResponder()
    }
    
    func pickerViewFirstSelection(pickerView: UIPickerView) {
        pickerView.selectRow(0, inComponent: 0, animated: true)
        self.pickerView(pickerView, didSelectRow: 0, inComponent: 0)
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        textFieldIdentifierScrollView(scrollView: scrollView, textField: textField)
        pickerViewFirstSelection(pickerView: loanPurposePicker)
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        hideTextFieldIdentifier(textField: textField)
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = UIEdgeInsets.zero
            confirmConstraint.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0)
            confirmConstraint.constant = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    @IBAction func amountSlider(_ sender: UISlider) {
        let currentAmount = round(sender.value / step) * step
        sender.value = currentAmount
        amountRequested = NSDecimalNumber(decimal: Decimal(Int(currentAmount)))
        numberFomatter.numberStyle = NumberFormatter.Style.decimal
        amountRequestedString = numberFomatter.string(from: amountRequested)!
        loanAmountDisplay.text = "Loan Amount : ₦ \(amountRequestedString)"
        money = Double(currentAmount)
        amount = Double(sender.value)
        let monthlyRepay = round((totalRepay() / currentDurationD) * 100) / 100
        let theMonthly = NSDecimalNumber(decimal: Decimal(monthlyRepay))
        numberFomatter.numberStyle = NumberFormatter.Style.decimal
        monthlyRepayString = numberFomatter.string(from: theMonthly)!
        monthly = Double(monthlyRepay)
        monthlyRepayment.text = "₦ \(monthlyRepayString)"
    }
    
    @IBAction func durationSlider(_ sender: UISlider) {
        let dura = round(sender.value / steps) * steps
        sender.value = dura
        let currentDuration = Int(dura)
        loanDuration.text = "Loan Duration : \(String(currentDuration)) Months"
        currentDurationD = Double(sender.value)
        let monthlyRepay2 = round((totalRepay() / currentDurationD) * 100) / 100
        let theMonthly2 = NSDecimalNumber(decimal: Decimal(monthlyRepay2))
        numberFomatter.numberStyle = NumberFormatter.Style.decimal
        monthlyRepayString2 = numberFomatter.string(from: theMonthly2)!
        monthly = monthlyRepay2
        monthlyRepayment.text = "₦ \(monthlyRepayString2)"
    }
    
    @IBAction func confirm(_ sender: UIButton) {
        dismissKeyboard()
        moneyRepay = totalRepay()
        tenior = Int(currentDurationD)
        self.view.endEditing(true)
        if purposeSelected.isEmpty {
            self.displayAlertMessage(userInput: "Please Select A Loan Purpose")
            return
        }
        if kinName == "" || kinPhone == "" || kinAddress == "" || kinRelationship == "" || email == "" || maritalStatus == "" || gender == "" || telephone == "" || homeAddress == "" {
            performSegue(withIdentifier: "informationUpdate", sender: self)
        } else if (bankName == "") || (bankAccountNo == "") {
            performSegue(withIdentifier: "bankAccountSet", sender: self)
        } else {
            displayLoanConfirmation()
        }
    }
    
    func totalRepay() -> Double {
        let dateComponents = calender.dateComponents([.day, .month, .year], from: date as Date)
        let day = Double(dateComponents.day!)
        let month = Double(dateComponents.month!)
        if month == 1 {
            endMonthDay = 28
        } else {
            endMonthDay = 30
        }
        let first = ((((endMonthDay - day) * 0.0427 * amount) / 31) + amount)
        total = round(((0.0427 * currentDurationD * first) + first) * 100) / 100
        let theTotal = NSDecimalNumber(decimal: Decimal(total))
        numberFomatter.numberStyle = NumberFormatter.Style.decimal
        totalRepayString = numberFomatter.string(from: theTotal)!
        return total
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return purposeList.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return purposeList[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        self.purpose.text = purposeList[row]
        purposeSelected = "\(purposeList[row])"
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        let backItem = UIBarButtonItem()
        backItem.title = ""
        navigationItem.backBarButtonItem = backItem
        if segue.identifier == "informationUpdate" {
            let destVC = segue.destination as! InformationUpdateViewController
            destVC.monthly = monthly
            destVC.money = money
            destVC.moneyRepay = moneyRepay
            destVC.purposeSelected = purposeSelected
            destVC.tenior = tenior
            destVC.amountRequestedString = amountRequestedString
        }
        if segue.identifier == "bankAccountSet" {
            let destVC = segue.destination as! AccountViewController
            destVC.monthly = monthly
            destVC.money = money
            destVC.moneyRepay = moneyRepay
            destVC.purposeSelected = purposeSelected
            destVC.tenior = tenior
            destVC.amountRequestedString = amountRequestedString
        }
    }
    
    func loanPost() {
        startSpinner(viewController: self, button: confirmButton)
        let url = NSURL(string: "\(endPoint)/admin/cashrequests")
        let session = URLSession.shared
        let request = NSMutableURLRequest(url: url! as URL)
        request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let paramString = "oracle_no=\(staffId)&bank_name=\(bankName)&bank_account_no=\(bankAccountNo)&repayment_duration=\(tenior)&loan_purpose=\(purposeSelected)&companyName=\(companyName)&amount=\(amount)&monthly_repayment=\(monthly)&total_repayment=\(moneyRepay)&platform=iOS&bvn=\(bvn)"
        request.httpBody = paramString.data(using: String.Encoding.utf8)
        
        let task = session.dataTask(with: request as URLRequest) { (data, response, error) in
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
                    DispatchQueue.main.async() { () -> Void in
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
        let myUrl = NSURL(string: urlWithParams)
        let request = NSMutableURLRequest(url: myUrl! as URL)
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
                                defaults.set(self.apiPurposeArray, forKey: "LoanPurpose")
                                defaults.set(self.statusArray, forKey: "LoanStatuses")
                                defaults.set(self.apiAmountArray, forKey: "LoanAmount")
                                defaults.set(self.apiLoanStart, forKey: "LoanStart")
                                defaults.set(self.apiLoanEnd, forKey: "LoanEnd")
                                defaults.set(self.apiMonthlyRepayment, forKey: "LoanMonthlyRepayment")
                                defaults.set(self.apiTotalRepayment, forKey: "LoanTotalRepayment")
                                stopSpinner(button: self.confirmButton)
                                self.performSegue(withIdentifier: "loanRequestToHome", sender: self)
                            }
                        }
                    } catch {
                        // Handle parsing error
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
    
    func displayLoanConfirmation() {
        let loanConfirm = UIAlertController(title: "Payment Confirmation", message: "Please Confirm Your Loan Details \nAmount:₦ \(amountRequestedString) \nLoan Duration: \(tenior) Months\nBank Name: \(bankName)\n Bank Account Number: \(bankAccountNo) ", preferredStyle: .alert)
        loanConfirm.addAction(UIAlertAction(title: "ok", style: .default, handler: { _ in
            self.loanPost()
        }))
        loanConfirm.addAction(UIAlertAction(title: "cancel", style: .default, handler: nil))
        self.present(loanConfirm, animated: true, completion: nil)
    }
    
    func displayAlertMessage(userInput: String) {
        let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
