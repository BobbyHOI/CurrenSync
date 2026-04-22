//
//  UnregisteredCompanyViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 27/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class UnregisteredCompanyViewController: UIViewController, UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var Name: UITextField!
    @IBOutlet weak var phoneNumber: UITextField!
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var company: UITextField!
    @IBOutlet weak var companyContactName: UITextField!
    @IBOutlet weak var companyContactEmail: UITextField!
    @IBOutlet weak var companyContactPhone: UITextField!
    @IBOutlet weak var noOfEmployees: UITextField!
    @IBOutlet weak var country: UITextField!
    @IBOutlet weak var countryPhoneCode: UITextField!
    @IBOutlet weak var signUp: UIButton!
    @IBOutlet weak var checkBox: UIImageView!
    @IBOutlet weak var checkTick: UIImageView!
    @IBOutlet weak var signUpConstraint: NSLayoutConstraint!
    
    var countryPicker = UIPickerView()
    var employeePicker = UIPickerView()
    var codeCountryPicker = UIPickerView()
    
    var nameCustomer = ""
    var phoneNo = ""
    var emailCustomer = ""
    var companyName = ""
    var companyContactNam = ""
    var companyContactMail = ""
    var companyContantTelephone = ""
    var employees = ""
    var countrySelected = ""
    var checkBoxActive = false
    
    var employeelist = ["1 - 10 Employees", "11 - 50 Employees", "51 - 200 Employees", "201 - 1000 Employees", "1000+ Employees"]
    var countries = ["Algeria", "Angola", "Benin", "Botswana", "Burkina Faso", "Burundi", "Cameroon", "cape Verde", "Central Africa Republic", "Chad", "comoros", "Congo - Brazzaville", "Congo - Kinasha ", "Cote d'Ivoire", "Djibouti", "Egypt", "Equatorial Guinea", "Eritrea", "Ethiopia", "Gabon", "Gambia", "Ghana", "Guinea", "Guinea - Bissau", "Kenya", "Lesotho", "Libya", "Madagascar", "Malawi", "Mali", "Mauritania", "Mauritius", "Mayotte", "Morocco", "Mozambique", "Namibia", "Niger", "Nigeria", "Rwanda", "Reunion", "Saint Helena", "senegal", "Seychelles", "Sierra Leone", "Somalia", "South Africa", "Sudan", "Swaziland", "Sao Tome and Principle", "Tanzania", "Togo", "Tunisia", "Uganda", "Western Sahara", "Zambia", "Zimbabwe"]
    var phoneCode = ["+234 Nigeria", "+944 United Kingdom"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.view.addGestureRecognizer(tap)
        
        countryPicker.delegate = self
        countryPicker.dataSource = self
        countryPicker.tag = 0
        country.delegate = self
        self.country.inputView = countryPicker
        countryPicker.backgroundColor = .white
        
        employeePicker.delegate = self
        employeePicker.dataSource = self
        employeePicker.tag = 1
        self.noOfEmployees.inputView = employeePicker
        employeePicker.backgroundColor = .white
        
        self.noOfEmployees.inputAccessoryView = toolBar
        self.country.inputAccessoryView = toolBar
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkBoxActive = false
        checkTick.isHidden = true
        self.extendedLayoutIncludesOpaqueBars = true
        self.automaticallyAdjustsScrollViewInsets = false
        self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        
        let navBar = self.navigationController?.navigationBar
        self.navigationItem.title = "Register Company"
        navBar?.barTintColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        navBar?.tintColor = .white
        navBar?.isTranslucent = false
        navBar?.titleTextAttributes = [NSForegroundColorAttributeName: UIColor.white]
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func dismissKeyboard() {
        self.view.endEditing(true)
        self.resignFirstResponder()
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = .zero
            signUpConstraint.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0)
            signUpConstraint.constant = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    @IBAction func checkBoxSetter(_ sender: UIButton) {
        if checkBoxActive == false {
            checkBoxActive = true
            checkTick.isHidden = false
        } else {
            checkBoxActive = false
            checkTick.isHidden = true
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        textFieldIdentifierScrollView(scrollView: scrollView, textField: textField)
        if textField == country {
            pickerViewFirstSelection(pickerView: countryPicker)
        }
        if textField == noOfEmployees {
            pickerViewFirstSelection(pickerView: employeePicker)
        }
    }
    
    func pickerViewFirstSelection(pickerView: UIPickerView) {
        pickerView.selectRow(0, inComponent: 0, animated: true)
        self.pickerView(pickerView, didSelectRow: 0, inComponent: 0)
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        hideTextFieldIdentifier(textField: textField)
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView.tag == 0 {
            return countries.count
        } else {
            return employeelist.count
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 0 {
            return countries[row]
        } else {
            return employeelist[row]
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView.tag == 0 {
            self.country.text = countries[row]
        } else {
            self.noOfEmployees.text = employeelist[row]
        }
    }
    
    @IBAction func registerCompany(_ sender: UIButton) {
        nameCustomer = Name.text!
        phoneNo = phoneNumber.text!
        emailCustomer = email.text!
        companyName = company.text!
        companyContactNam = companyContactName.text!
        companyContactMail = companyContactEmail.text!
        companyContantTelephone = companyContactPhone.text!
        employees = noOfEmployees.text!
        countrySelected = country.text!
        
        let isEmailAddressValid = isValidEmailAddress(emailAddressString: emailCustomer)
        let contactEmailAddressValid = isValidEmailAddress(emailAddressString: companyContactMail)
        
        if (nameCustomer.isEmpty || phoneNo.isEmpty || emailCustomer.isEmpty || companyName.isEmpty || companyContactNam.isEmpty || companyContactMail.isEmpty || employees.isEmpty || countrySelected.isEmpty || companyContantTelephone.isEmpty) {
            self.displayAlertMessage(userInput: "All Fields Are Required")
            return
        } else if (phoneNo.characters.count != 11) {
            self.displayAlertMessage(userInput: "Phone Number is Incomplete")
            return
        } else if (companyContantTelephone.characters.count != 11) {
            self.displayAlertMessage(userInput: "Contact Phone Number is Incomplete")
            return
        } else if checkBoxActive == false {
            self.displayAlertMessage(userInput: "Agree to CurrenSync Terms and Conditions")
            return
        } else if isEmailAddressValid && contactEmailAddressValid {
            self.view.endEditing(true)
            DispatchQueue.main.async { () -> Void in
                self.companyUnregistered()
            }
        } else if !isEmailAddressValid {
            self.displayAlertMessage(userInput: "Email address is not valid")
        } else if !contactEmailAddressValid {
            self.displayAlertMessage(userInput: "Contact Email address is not valid")
        }
    }
    
    func companyUnregistered() {
        startSpinner(viewController: self, button: signUp)
        let url = NSURL(string: "\(endPoint)/submit-missing-company")
        let session = URLSession.shared
        let request = NSMutableURLRequest(url: url! as URL)
        request.httpMethod = "POST"
        let paramString = "fullName=\(nameCustomer)&companyName=\(companyName)&contactPersonEmail=\(companyContactMail)&contactPersonName=\(companyContactNam)&country=\(countrySelected)&email=\(emailCustomer)&numberOfEmployees=\(employees)&phone=\(phoneNo)&platform=iOS"
        request.httpBody = paramString.data(using: .utf8)
        
        let task = session.dataTask(with: request as URLRequest) { (data, response, error) in
            if error != nil {
                DispatchQueue.main.async() {
                    stopSpinner(button: self.signUp)
                    self.displayAlertMessage(userInput: "Please Check Internet Connectivity")
                }
                return
            }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 201:
                    DispatchQueue.main.async() { () -> Void in
                        stopSpinner(button: self.signUp)
                        self.performSegue(withIdentifier: "registerToHome", sender: self)
                    }
                case 404:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.signUp)
                        self.displayAlertMessage(userInput: "Resource not found. Please contact support")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.signUp)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.signUp)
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
        xButton.titleLabel?.font = UIFont(name: "Quicksand-Bold", size: 15.0)
        
        self.view.addSubview(alertLabel)
        self.view.addSubview(xButton)
    }
    
    func xButtonAction() {
        UIView.animate(withDuration: 1.5, animations: {
            self.alertLabel.alpha = 0.0
        })
        xButton.isHidden = true
    }
}
