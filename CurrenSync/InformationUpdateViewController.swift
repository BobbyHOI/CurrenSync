//
//  InformationUpdateViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 25/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class InformationUpdateViewController: UIViewController,UITextFieldDelegate, UIPickerViewDataSource, UIPickerViewDelegate {
    
    @IBOutlet weak var scrollView: UIScrollView!
    
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var dob: UITextField!
    @IBOutlet weak var gender: UITextField!
    @IBOutlet weak var maritalStatus: UITextField!
    @IBOutlet weak var telephone: UITextField!
    @IBOutlet weak var employmentDate: UITextField!
    @IBOutlet weak var homeAddress: UITextField!
    
    @IBOutlet weak var kinNameField: UITextField!
    @IBOutlet weak var kinPhoneField: UITextField!
    @IBOutlet weak var kinAddressField: UITextField!
    @IBOutlet weak var kinRelField: UITextField!
    
    @IBOutlet weak var updateInfo: UIButton!
    @IBOutlet weak var updateConstraint: NSLayoutConstraint!
    
    var monthly  = 0.0; var money = 0.0; var moneyRepay = 0.0; var tenior = 0
    var amountRequestedString = ""; var purposeSelected = ""
    var companyName = defaults.string(forKey: "Company")!; var bankNameSelected = ""; var bankAccountTyped = ""
    var emailValid = 0; var emailEntered = ""; var dobEntered = ""; var genderEntered = ""; var maritalStatusEntered = ""
    var telephoneEntered = ""; var employmentDateEntered = defaults.string(forKey: "EmploymentDate")!; var homeAddressEntered = ""
    var kinNameEntered = ""; var kinPhoneEntered = ""; var kinAddressEntered = ""; var kinRelEntered = ""
    var tokenType = defaults.string(forKey: "TokenType")!; var accessToken = defaults.string(forKey: "TokenAccess")!
    var staffId = defaults.string(forKey: "StaffId")!; var lastName = defaults.string(forKey: "LastName")!; var firstName = defaults.string(forKey: "FirstName")!
    var bvnDob = defaults.string(forKey: "BVNDOB")!; var bvn = defaults.string(forKey: "BVN")!
    var stateOfOrigin = defaults.string(forKey: "StateOfOrigin")!; var lgaOfOrigin = defaults.string(forKey: "LgaOfOrigin")!
    var validationStatus = 0; var genderPicker = UIPickerView(); var maritalStatusPicker = UIPickerView(); var kinRelationshipPicker = UIPickerView()
    let datePicker: UIDatePicker = UIDatePicker(); let employmentDatePicker: UIDatePicker = UIDatePicker(); let dateFormatter: DateFormatter = DateFormatter()
    var genders = ["Male","Female"]; var maritalStatuses = ["Single","Married","Divorced","Widowed"]; var kinRelationships = ["Sibling","Parent","Wife","Husband","Son","Daughters","Cousin","Uncle","Nephew","Niece","Other"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let tap : UITapGestureRecognizer = UITapGestureRecognizer(target: self,action: #selector(self.dismissKeyboard)); self.view.addGestureRecognizer(tap)
        let toolBar = UIToolbar(); toolBar.barStyle = UIBarStyle.default; toolBar.isTranslucent = true; toolBar.backgroundColor = UIColor.white
        toolBar.tintColor = UIColor.black; toolBar.sizeToFit()
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonSystemItem.flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: UIBarButtonItemStyle.plain, target: self, action: #selector(self.dismissKeyboard))
        toolBar.setItems([spaceButton, doneButton], animated: false); toolBar.isUserInteractionEnabled = true
        self.extendedLayoutIncludesOpaqueBars = true; self.automaticallyAdjustsScrollViewInsets = false; self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let navBar = self.navigationController?.navigationBar; self.navigationItem.title = "Info Update"; navBar?.tintColor = UIColor.white
        navBar?.isTranslucent = false; navBar?.titleTextAttributes = [NSForegroundColorAttributeName : UIColor.white]
        email.text = defaults.string(forKey: "Email")!; dob.text = defaults.string(forKey: "DOB")!; gender.text = defaults.string(forKey: "Sex")!
        maritalStatus.text = defaults.string(forKey: "MaritalStatus")!; telephone.text = defaults.string(forKey: "Telephone")!; homeAddress.text = defaults.string(forKey: "Address")!
        kinNameField.text = defaults.string(forKey: "KinName")!; kinPhoneField.text = defaults.string(forKey: "KinPhone")!; kinAddressField.text = defaults.string(forKey: "KinAddress")!; kinRelField.text = defaults.string(forKey: "KinRelationship")!
        DispatchQueue.main.async { () -> Void in
            self.notEmptytextFieldLabel(textField: self.email); self.notEmptytextFieldLabel(textField: self.dob); self.notEmptytextFieldLabel(textField: self.gender)
            self.notEmptytextFieldLabel(textField: self.maritalStatus); self.notEmptytextFieldLabel(textField: self.telephone); self.notEmptytextFieldLabel(textField: self.homeAddress)
            self.notEmptytextFieldLabel(textField: self.kinNameField); self.notEmptytextFieldLabel(textField: self.kinPhoneField); self.notEmptytextFieldLabel(textField: self.kinAddressField); self.notEmptytextFieldLabel(textField: self.kinRelField)
        }
        genderPicker.delegate = self; genderPicker.dataSource = self; genderPicker.tag = 0; self.gender.inputView = genderPicker
        maritalStatusPicker.delegate = self; maritalStatusPicker.dataSource = self; maritalStatusPicker.tag = 1; self.maritalStatus.inputView = maritalStatusPicker
        kinRelationshipPicker.delegate = self; kinRelationshipPicker.dataSource = self; kinRelationshipPicker.tag = 2; self.kinRelField.inputView = kinRelationshipPicker
        self.kinRelField.inputAccessoryView = toolBar; self.gender.inputAccessoryView = toolBar; self.maritalStatus.inputAccessoryView = toolBar
        genderPicker.backgroundColor = UIColor.white; maritalStatusPicker.backgroundColor = UIColor.white; kinRelationshipPicker.backgroundColor = UIColor.white
        datePicker.timeZone = NSTimeZone.local; datePicker.backgroundColor = UIColor.white; employmentDatePicker.timeZone = NSTimeZone.local; employmentDatePicker.backgroundColor = UIColor.white
        datePicker.addTarget(self, action: #selector(self.datePickerValueChanged(_:)), for: .valueChanged); employmentDatePicker.addTarget(self, action: #selector(self.employeeDatePickerValueChanged(_:)), for: .valueChanged)
        datePicker.datePickerMode = UIDatePickerMode.date; employmentDatePicker.datePickerMode = UIDatePickerMode.date
        dob.inputView = datePicker; dob.inputAccessoryView = toolBar
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if email.text == "" || gender.text == "" || maritalStatus.text == "" || telephone.text == "" || homeAddress.text == "" || kinNameField.text == "" || kinPhoneField.text  == "" || kinAddressField.text == "" || kinRelField.text == "" {
            self.updateInfo.isEnabled = false; self.updateInfo.backgroundColor = UIColor.gray
        }
        buttonEnablerAddTarget(); self.extendedLayoutIncludesOpaqueBars = true; self.automaticallyAdjustsScrollViewInsets = false
        self.navigationItem.setHidesBackButton(false, animated: false); self.navigationController?.setNavigationBarHidden(false, animated: false)
        let navBar = self.navigationController?.navigationBar; self.navigationItem.title = "Info Update"; navBar?.barTintColor = UIColor(red:0.20, green:0.60, blue:0.86, alpha:1.0)
        navBar?.tintColor = UIColor.white; navBar?.isTranslucent = false; navBar?.titleTextAttributes = [NSForegroundColorAttributeName : UIColor.white]
        let notificationCenter = NotificationCenter.default; notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!; let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue; let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        if notification.name == Notification.Name.UIKeyboardWillHide { scrollView.contentInset = UIEdgeInsets.zero; updateConstraint.constant = 0 }
        else { scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0); updateConstraint.constant = keyboardViewEndFrame.height }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    func dismissKeyboard() { self.view.endEditing(true); self.resignFirstResponder() }
    func buttonEnablerAddTarget(){
        email.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged); dob.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        gender.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged); maritalStatus.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        telephone.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged); homeAddress.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        kinNameField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged); kinPhoneField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        kinAddressField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged); kinRelField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
    }
    func buttonEnabler(textField:UITextField){
        if email.text != "" && dob.text != "" && telephone.text != "" && homeAddress.text != "" && kinNameField.text != "" && kinPhoneField.text != "" && kinAddressField.text != ""{
            updateInfo.isEnabled = true; updateInfo.backgroundColor = UIColor(red:0.20, green:0.60, blue:0.86, alpha:1.0)
        }else{ updateInfo.isEnabled = false; updateInfo.backgroundColor = UIColor.gray }
    }
    func datePickerValueChanged(_ sender: UIDatePicker){ dateFormatter.dateFormat = "dd-MM-yyyy"; let selectedDate: String = dateFormatter.string(from: sender.date); dob.text = selectedDate }
    func employeeDatePickerValueChanged(_ sender: UIDatePicker){ dateFormatter.dateFormat = "dd-MM-yyyy" }
    
    @IBAction func updateInformation(_ sender: UIButton) {
        dobEntered = dob.text!; genderEntered = gender.text!; maritalStatusEntered = maritalStatus.text!; telephoneEntered = telephone.text!; homeAddressEntered = homeAddress.text!; kinNameEntered = kinNameField.text!; kinPhoneEntered = kinPhoneField.text!; kinAddressEntered = kinAddressField.text!; kinRelEntered = kinRelField.text!; emailEntered = email.text!
        let isEmailAddressValid = isValidEmailAddress(emailAddressString: emailEntered)
        if dobEntered.isEmpty || genderEntered.isEmpty || maritalStatusEntered.isEmpty || telephoneEntered.isEmpty || homeAddressEntered.isEmpty || kinNameEntered.isEmpty || kinPhoneEntered.isEmpty || kinAddressEntered.isEmpty || kinRelEntered.isEmpty { self.displayAlertMessage(userInput: "All Fields Are Required"); return }
        else if telephoneEntered.characters.count != 11{ self.displayAlertMessage(userInput: "Phone Number Incomplete"); return }
        else if isEmailAddressValid == true { emailValid = 1; self.view.endEditing(true); DispatchQueue.main.async { ()-> Void in self.profileUpdate() } } 
        else { self.displayAlertMessage(userInput: "Email address is not valid"); return }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField); textFieldIdentifierScrollView(scrollView: scrollView, textField: textField)
        if textField == kinRelField { pickerViewFirstSelection(pickerView: kinRelationshipPicker) }
        if textField == maritalStatus { pickerViewFirstSelection(pickerView: maritalStatusPicker) }
        if textField == gender { pickerViewFirstSelection(pickerView: genderPicker) }
    }
    func textFieldDidEndEditing(_ textField: UITextField) { hideTextFieldIdentifier(textField: textField) }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { textField.resignFirstResponder(); return true }
    func notEmptytextFieldLabel(textField: UITextField){ if textField.text! != "" { floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField) } }
    func pickerViewFirstSelection(pickerView : UIPickerView){ pickerView.selectRow(0, inComponent: 0, animated: true); self.pickerView(pickerView, didSelectRow: 0, inComponent: 0) }
    func numberOfComponents(in pickerView: UIPickerView) -> Int{ return 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int{
        if pickerView.tag == 0  { return genders.count }
        if pickerView.tag == 1{ return maritalStatuses.count }
        if pickerView.tag == 2{ return kinRelationships.count }
        return 0
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 0  { return genders[row] }
        if pickerView.tag == 1{ return maritalStatuses[row] }
        if pickerView.tag == 2{ return kinRelationships[row] }
        return nil
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView.tag == 0 { self.gender.text = genders[row] }
        if pickerView.tag == 1 { self.maritalStatus.text = maritalStatuses[row] }
        if pickerView.tag == 2 { self.kinRelField.text = kinRelationships[row] }
    }
    
    func profileUpdate(){
        startSpinner(viewController: self, button: updateInfo); let scriptUrl = "\(endPoint)/admin/profile/"; let urlWithParams = scriptUrl + "\(staffId)/company/\(companyName)"
        let myUrl = NSURL(string: urlWithParams); let session = URLSession.shared; let request = NSMutableURLRequest(url: myUrl! as URL); request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let paramString = "email=\(emailEntered)&dob=\(dobEntered)&sex=\(genderEntered)&marital_status=\(maritalStatusEntered)&telephone=\(telephoneEntered)&start_date=\(employmentDateEntered)&address_line1=\(homeAddressEntered)&kin_name=\(kinNameEntered)&kin_phone=\(kinPhoneEntered)&kin_address=\(kinAddressEntered)&kin_relationship=\(kinRelEntered)&state_of_origin=\(stateOfOrigin)&lga_of_origin=\(lgaOfOrigin)&bvn=\(bvn)"
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type"); request.setValue("PATCH", forHTTPHeaderField: "X-HTTP-Method-Override")
        request.httpBody = paramString.data(using: String.Encoding.utf8)
        let task = session.dataTask(with: request as URLRequest) {(data, response, error) in
            if error != nil { DispatchQueue.main.async(){ stopSpinner(button: self.updateInfo); self.displayAlertMessage(userInput: "Please Check Internet Connectivity") }; return }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    DispatchQueue.main.async() { () -> Void in
                        defaults.set(self.emailEntered, forKey: "Email"); defaults.set(self.dobEntered, forKey: "DOB")
                        defaults.set(self.homeAddressEntered, forKey: "Address"); defaults.set(self.telephoneEntered, forKey: "Telephone")
                        defaults.set(self.kinNameEntered, forKey: "KinName"); defaults.set(self.kinPhoneEntered, forKey: "KinPhone")
                        defaults.set(self.kinAddressEntered, forKey: "KinAddress"); defaults.set(self.kinRelEntered, forKey: "KinRelationship")
                        defaults.set(self.genderEntered, forKey: "Sex"); defaults.set(self.maritalStatusEntered, forKey: "MaritalStatus")
                        stopSpinner(button: self.updateInfo); self.performSegue(withIdentifier: "updateToHome", sender: self)
                    }
                case 404:
                    DispatchQueue.main.async(){
                        stopSpinner(button: self.updateInfo)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async(){
                        stopSpinner(button: self.updateInfo)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default: DispatchQueue.main.async(){ stopSpinner(button: self.updateInfo); self.displayAlertMessage(userInput: "An Error Occured Please Try Again") }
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
