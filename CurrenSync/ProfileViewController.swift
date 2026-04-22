//
//  ProfileViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 24/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class ProfileViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var employmentDate: UITextField!
    @IBOutlet weak var staffId: UITextField!
    @IBOutlet weak var fullName: UITextField!
    @IBOutlet weak var email: UITextField!
    @IBOutlet weak var dob: UITextField!
    @IBOutlet weak var job: UITextField!
    @IBOutlet weak var phoneNo: UITextField!
    @IBOutlet weak var address: UITextField!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var updateButton: UIButton!
    @IBOutlet weak var updateConstraint: NSLayoutConstraint!
    
    let datePicker: UIDatePicker = UIDatePicker()
    let employmentDatePicker: UIDatePicker = UIDatePicker()
    let dateFormatter: DateFormatter = DateFormatter()
    
    var emailEntered = ""
    var dobEntered = ""
    var telephoneEntered = ""
    var employmentDateEntered = defaults.string(forKey: "EmploymentDate")!
    var homeAddressEntered = ""
    var fullNameEntered = ""
    
    var tokenType = defaults.string(forKey: "TokenType")!
    var accessToken = defaults.string(forKey: "TokenAccess")!
    var company = defaults.string(forKey: "Company")!
    var staffIdStored = defaults.string(forKey: "StaffId")!
    var lastName = defaults.string(forKey: "LastName")!
    var kinName = defaults.string(forKey: "KinName")!
    var kinPhone = defaults.string(forKey: "KinPhone")!
    var kinAddress = defaults.string(forKey: "KinAddress")!
    var kinRel = defaults.string(forKey: "KinRelationship")!
    var gender = defaults.string(forKey: "Sex")!
    var maritalStatus = defaults.string(forKey: "MaritalStatus")!
    var stateOfOrigin = defaults.string(forKey: "StateOfOrigin")!
    var lgaOfOrigin = defaults.string(forKey: "LgaOfOrigin")!
    var bvn = defaults.string(forKey: "BVN")!
    var profileImageStore = defaults.string(forKey: "ProfilePicture")!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        self.view.addGestureRecognizer(tap)
        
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
        
        staffId.text = defaults.string(forKey: "StaffId")!
        fullName.text = defaults.string(forKey: "FullName")!
        email.text = defaults.string(forKey: "Email")!
        dob.text = defaults.string(forKey: "DOB")!
        address.text = defaults.string(forKey: "Address")!
        job.text = defaults.string(forKey: "Job")!
        phoneNo.text = defaults.string(forKey: "Telephone")!
        
        DispatchQueue.main.async { () -> Void in
            self.notEmptytextField(textField: self.staffId)
            self.notEmptytextField(textField: self.email)
            self.notEmptytextField(textField: self.dob)
            self.notEmptytextField(textField: self.fullName)
            self.notEmptytextField(textField: self.job)
            self.notEmptytextField(textField: self.phoneNo)
            self.notEmptytextField(textField: self.address)
        }
        
        datePicker.timeZone = NSTimeZone.local
        datePicker.backgroundColor = .white
        employmentDatePicker.timeZone = NSTimeZone.local
        employmentDatePicker.backgroundColor = .white
        datePicker.addTarget(self, action: #selector(self.datePickerValueChanged(_:)), for: .valueChanged)
        employmentDatePicker.addTarget(self, action: #selector(self.employeeDatePickerValueChanged(_:)), for: .valueChanged)
        datePicker.datePickerMode = .date
        employmentDatePicker.datePickerMode = .date
        dob.inputView = datePicker
        dob.inputAccessoryView = toolBar
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if staffId.text == "" || fullName.text == "" || email.text == "" || address.text == "" || job.text == "" || phoneNo.text == "" {
            self.updateButton.isEnabled = false
            self.updateButton.backgroundColor = .gray
        }
        buttonEnablerAddTarget()
        let profilePicture = defaults.object(forKey: "ProfilePictureData")
        if profilePicture == nil {
            profileImage.image = UIImage(named: profileImageStore)
        } else {
            profileImage.image = UIImage(data: profilePicture as! Data)
        }
        self.profileImage.contentMode = .scaleAspectFill
        self.profileImage.layer.cornerRadius = self.profileImage.frame.size.width / 2
        self.profileImage.clipsToBounds = true
        self.extendedLayoutIncludesOpaqueBars = true
        self.automaticallyAdjustsScrollViewInsets = false
        self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        
        let navBar = self.navigationController?.navigationBar
        self.navigationItem.title = "Profile"
        navBar?.barTintColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        navBar?.tintColor = .white
        navBar?.isTranslucent = false
        navBar?.titleTextAttributes = [NSForegroundColorAttributeName: UIColor.white]
        
        let moreButton = UIButton(type: .custom)
        moreButton.setImage(UIImage(named: "home"), for: .normal)
        moreButton.frame = CGRect(x: 0, y: 0, width: 30, height: 20)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(self.moreButtonAction), for: .touchUpInside)
        let item1 = UIBarButtonItem(customView: moreButton)
        navigationItem.setRightBarButton(item1, animated: false)
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
    }
    
    func moreButtonAction() {
        let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "home") as! HomeViewController
        self.navigationController?.pushViewController(homeVC, animated: true)
    }
    
    func dismissKeyboard() {
        self.view.endEditing(true)
        self.resignFirstResponder()
    }
    
    func buttonEnablerAddTarget() {
        staffId.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        fullName.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        email.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        dob.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        address.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        job.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        phoneNo.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
    }
    
    func buttonEnabler(textField: UITextField) {
        if staffId.text != "" && fullName.text != "" && email.text != "" && address.text != "" && job.text != "" && phoneNo.text != "" {
            updateButton.isEnabled = true
            updateButton.backgroundColor = UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0)
        } else {
            updateButton.isEnabled = false
            updateButton.backgroundColor = .gray
        }
    }
    
    func datePickerValueChanged(_ sender: UIDatePicker) {
        dateFormatter.dateFormat = "dd-MM-yyyy"
        let selectedDate: String = dateFormatter.string(from: sender.date)
        dob.text = selectedDate
    }
    
    func employeeDatePickerValueChanged(_ sender: UIDatePicker) {
        dateFormatter.dateFormat = "dd-MM-yyyy"
        let _ = dateFormatter.string(from: sender.date)
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = .zero
            updateConstraint.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0)
            updateConstraint.constant = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    func notEmptytextField(textField: UITextField) {
        if textField.text! != "" {
            floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        }
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        textFieldIdentifierScrollView(scrollView: scrollView, textField: textField)
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        hideTextFieldIdentifier(textField: textField)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func update(_ sender: UIButton) {
        emailEntered = email.text!
        dobEntered = dob.text!
        telephoneEntered = phoneNo.text!
        homeAddressEntered = address.text!
        fullNameEntered = fullName.text!
        let isEmailAddressValid = isValidEmailAddress(emailAddressString: emailEntered)
        self.view.endEditing(true)
        if telephoneEntered.characters.count != 11 {
            displayAlertMessage(userInput: "Telephone No Incomplete")
        } else if emailEntered.isEmpty || dobEntered.isEmpty || homeAddressEntered.isEmpty || telephoneEntered.isEmpty {
            displayAlertMessage(userInput: "All Fields Required")
        } else if isEmailAddressValid {
            self.view.endEditing(true)
            DispatchQueue.main.async { () -> Void in
                self.profileUpdate()
            }
        } else {
            self.displayAlertMessage(userInput: "Email address is not valid")
        }
    }
    
    func profileUpdate() {
        startSpinner(viewController: self, button: updateButton)
        let scriptUrl = "\(endPoint)/admin/profile/"
        let urlWithParams = scriptUrl + "\(staffIdStored)/company/\(company)"
        let myUrl = NSURL(string: urlWithParams)
        let session = URLSession.shared
        let request = NSMutableURLRequest(url: myUrl! as URL)
        request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let paramString = "email=\(emailEntered)&dob=\(dobEntered)&sex=\(gender)&marital_status=\(maritalStatus)&telephone=\(telephoneEntered)&address_line1=\(homeAddressEntered)&kin_name=\(kinName)&kin_phone=\(kinPhone)&kin_address=\(kinAddress)&kin_relationship=\(kinRel)&state_of_origin=\(stateOfOrigin)&lga_of_origin=\(lgaOfOrigin)&bvn=\(bvn)"
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        request.setValue("PATCH", forHTTPHeaderField: "X-HTTP-Method-Override")
        request.httpBody = paramString.data(using: .utf8)
        
        let task = session.dataTask(with: request as URLRequest) { (data, response, error) in
            if error != nil {
                DispatchQueue.main.async() {
                    stopSpinner(button: self.updateButton)
                    self.displayAlertMessage(userInput: "Please Check Internet Connectivity")
                }
                return
            }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    DispatchQueue.main.async() { () -> Void in
                        defaults.set(self.emailEntered, forKey: "Email")
                        defaults.set(self.dobEntered, forKey: "DOB")
                        defaults.set(self.homeAddressEntered, forKey: "Address")
                        defaults.set(self.telephoneEntered, forKey: "Telephone")
                        defaults.set(self.kinName, forKey: "KinName")
                        defaults.set(self.kinPhone, forKey: "KinPhone")
                        defaults.set(self.kinAddress, forKey: "KinAddress")
                        defaults.set(self.kinRel, forKey: "KinRelationship")
                        defaults.set(self.gender, forKey: "Sex")
                        defaults.set(self.maritalStatus, forKey: "MaritalStatus")
                        stopSpinner(button: self.updateButton)
                    }
                case 404:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.updateButton)
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.updateButton)
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        stopSpinner(button: self.updateButton)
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
}
