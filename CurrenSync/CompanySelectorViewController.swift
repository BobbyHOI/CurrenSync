//
//  CompanySelectorViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 16/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

let defaults = UserDefaults.standard

class CompanySelectorViewController: UIViewController, UITextFieldDelegate, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, UIGestureRecognizerDelegate {
    
    @IBOutlet weak var staffIdField: UITextField!
    @IBOutlet weak var lastNameField: UITextField!
    @IBOutlet weak var bvnField: UITextField!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var selectCompanyButton: UIButton!
    @IBOutlet weak var proceedButton: UIButton!
    @IBOutlet weak var currenSyncLogo: UIImageView!
    @IBOutlet weak var companyTableViewHolder: UIView!
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var companyDropDown: UITableView!
    @IBOutlet weak var proceedlower: NSLayoutConstraint!
    
    var searchActive = false
    var cellIdentifier = "companyCellIdentifier"
    var companyFiltered: [String] = []
    var registeredCompanies: [String] = []
    var tableViewSelection = "Select a Company"
    var companyList = defaults.stringArray(forKey: "Companies") ?? []
    let companyNotFound: [String] = ["Others"]
    
    var serverCompanyId = NSNumber()
    var serverFullName = ""
    var serverFirstName = ""
    var serverLastName = ""
    var serverSex = ""
    var serverMaritalStatus = ""
    var serverStaffId = ""
    var serverEmail = ""
    var serverDob = ""
    var serverAddress = ""
    var serverJob = ""
    var serverTelephone = ""
    var serverKinName = ""
    var serverKinPhone = ""
    var serverKinAddress = ""
    var serverKinRelationship = ""
    var serveremploymentDate = ""
    var serverBankName = ""
    var serverBankAccountNo = ""
    var pin: NSNumber = 0
    var urlPicture = ""
    var serverStateOfOrigin = ""
    var serverLgaOfOrigin = ""
    
    var interestRate = 0.0
    var minimumTenior = 0
    var maximumTenior = 0
    var minimumAmount = 0
    var maximumAmount = 0
    
    var company = ""
    var staffId = ""
    var lastName = ""
    var bvn = ""
    var bvnDob = ""
    var validationStatus = false
    var keyboardHeight: CGFloat!
    var activeTextField: UITextField!
    var segueToPinTimer = Timer()
    var moveButton = 0
    
    var tokenType = ""
    var accessToken = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tokenType = defaults.string(forKey: "TokenType") ?? ""
        accessToken = defaults.string(forKey: "TokenAccess") ?? ""
        
        buttonEnablerAddTarget()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        tap.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tap)
        
        selectCompanyButton.setTitle(tableViewSelection, for: .normal)
    }
    
    func dismissKeyboard() {
        self.view.endEditing(true)
        companyTableViewHolder.isHidden = true
        faqLabel.isHidden = true
        faqDone.isHidden = true
    }
    
    func textFieldDidChange(notification: NSNotification) {
        if self.bvnField.text != "" && self.staffIdField.text != "" && self.lastNameField.text != "" {
            proceedButton.isEnabled = true
            proceedButton.backgroundColor = UIColor(red: 0.00, green: 0.31, blue: 0.44, alpha: 1.0)
        } else {
            proceedButton.isEnabled = false
            proceedButton.backgroundColor = .gray
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if (self.bvnField.text?.characters.count ?? 0) == 11 && self.staffIdField.text != "" && self.lastNameField.text != "" {
            proceedButton.isEnabled = true
            proceedButton.backgroundColor = UIColor(red: 0.00, green: 0.31, blue: 0.44, alpha: 1.0)
        } else {
            proceedButton.isEnabled = false
            proceedButton.backgroundColor = .gray
        }
        
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillHide, object: nil)
        notificationCenter.addObserver(self, selector: #selector(self.adjustForKeyboard), name: Notification.Name.UIKeyboardWillChangeFrame, object: nil)
        
        companyTableViewHolder.isHidden = true
    }
    
    func buttonEnablerAddTarget() {
        staffIdField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        lastNameField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
        bvnField.addTarget(self, action: #selector(self.buttonEnabler), for: .editingChanged)
    }
    
    func buttonEnabler(textField: UITextField) {
        if (self.bvnField.text?.characters.count ?? 0) == 11 && self.staffIdField.text != "" && self.lastNameField.text != "" {
            proceedButton.isEnabled = true
            proceedButton.backgroundColor = UIColor(red: 0.00, green: 0.31, blue: 0.44, alpha: 1.0)
        } else {
            proceedButton.isEnabled = false
            proceedButton.backgroundColor = .gray
        }
    }
    
    func adjustForKeyboard(notification: Notification) {
        let userInfo = notification.userInfo!
        let keyboardScreenEndFrame = (userInfo[UIKeyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)
        
        if notification.name == Notification.Name.UIKeyboardWillHide {
            scrollView.contentInset = .zero
            proceedlower.constant = 0
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height, right: 0)
            proceedlower.constant = keyboardViewEndFrame.height
            keyboardHeight = keyboardViewEndFrame.height
        }
        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        floatingPlaceholderScrollViewCenter(scrollView: scrollView, textField: textField)
        textFieldIdentifierScrollView(scrollView: scrollView, textField: textField)
        companyTableViewHolder.isHidden = true
        faqLabel.isHidden = true
        faqDone.isHidden = true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        hideTextFieldIdentifier(textField: textField)
    }
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchActive = true
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchActive = searchBar.text != ""
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchActive = false
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchActive = false
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        companyFiltered = companyList.filter({ (text) -> Bool in
            let tmp: NSString = text as NSString
            let range = tmp.range(of: searchText, options: .caseInsensitive)
            return range.location != NSNotFound
        })
        searchActive = true
        self.companyDropDown.reloadData()
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if searchActive && companyFiltered.count != 0 {
            return companyFiltered.count
        }
        if searchActive && companyFiltered.count == 0 && searchBar.text != "" {
            return companyNotFound.count
        }
        return companyList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        if searchActive {
            if companyFiltered.count == 0 && searchBar.text != "" {
                cell.textLabel?.text = companyNotFound[indexPath.row]
            } else if companyFiltered.count != 0 && searchBar.text != "" {
                cell.textLabel?.text = companyFiltered[indexPath.row]
            } else {
                cell.textLabel?.text = companyList[indexPath.row]
            }
        } else {
            cell.textLabel?.text = companyList[indexPath.row]
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if searchActive {
            if companyFiltered.count == 0 && searchBar.text != "" {
                tableViewSelection = companyNotFound[indexPath.row]
            } else if searchBar.text != "" && companyFiltered.count != 0 {
                tableViewSelection = companyFiltered[indexPath.row]
            }
        } else {
            tableViewSelection = companyList[indexPath.row]
        }
        
        if companyList.contains(tableViewSelection) {
            selectCompanyButton.setTitle(tableViewSelection, for: .normal)
            companyTableViewHolder.isHidden = true
        } else {
            performSegue(withIdentifier: "unregistered", sender: self)
            companyTableViewHolder.isHidden = true
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.textLabel?.font = UIFont(name: "Quicksand-Regular", size: 14.0)
    }
    
    @IBAction func selectCompany(_ sender: UIButton) {
        self.companyTableViewHolder.isHidden = false
    }
    
    @IBAction func proceed(_ sender: UIButton) {
        self.companyTableViewHolder.isHidden = true
        staffId = staffIdField.text ?? ""
        lastName = (lastNameField.text ?? "").uppercased()
        bvn = bvnField.text ?? ""
        company = selectCompanyButton.title(for: .normal) ?? ""
        
        if company == "Select a Company" {
            self.displayAlertMessage(userInput: "Please Select a Company")
            return
        }
        if staffId.isEmpty || lastName.isEmpty || bvn.isEmpty {
            self.displayAlertMessage(userInput: "All Fields Are Required")
            return
        } else if bvn.characters.count != 11 {
            displayAlertMessage(userInput: "Bank Verification Number Incomplete")
            return
        }
        
        self.view.endEditing(true)
        DispatchQueue.main.async {
            self.createUser()
        }
    }
    
    func createUser() {
        startSpinner(viewController: self, button: proceedButton)
        let scriptUrl = "\(endPoint)/get-started"
        let urlWithParams = scriptUrl + "?staffId=\(staffId)&lastName=\(lastName)&companyName=\(company)"
        let myUrl = URL(string: urlWithParams)
        let request = NSMutableURLRequest(url: myUrl!)
        request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
            if error != nil {
                DispatchQueue.main.async() {
                    stopSpinner(button: self.proceedButton)
                    self.displayAlertMessage(userInput: "Please Check Internet Connectivity")
                }
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        if let convertedJsonIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            let firstData = convertedJsonIntoDict["data"] as? [String: AnyObject]
                            self.serverFullName = firstData?["full_name"] as? String ?? ""
                            self.serverFirstName = firstData?["first_name"] as? String ?? ""
                            self.serverStaffId = firstData?["oracle_no"] as? String ?? ""
                            self.serverAddress = firstData?["address_line1"] as? String ?? ""
                            self.serverJob = firstData?["current_job_title"] as? String ?? ""
                            self.serverLastName = firstData?["last_name"] as? String ?? ""
                            self.bvnDob = firstData?["bvn_dob"] as? String ?? ""
                            self.serverTelephone = firstData?["telephone"] as? String ?? ""
                            self.serverEmail = firstData?["email"] as? String ?? ""
                            self.serverKinName = firstData?["kin_name"] as? String ?? ""
                            self.serverKinPhone = firstData?["kin_phone"] as? String ?? ""
                            self.serverKinAddress = firstData?["kin_address"] as? String ?? ""
                            self.serverKinRelationship = firstData?["kin_relationship"] as? String ?? ""
                            self.serverSex = firstData?["sex"] as? String ?? ""
                            self.serverMaritalStatus = firstData?["marital_status"] as? String ?? ""
                            self.serverStateOfOrigin = firstData?["state_of_origin"] as? String ?? ""
                            self.serverLgaOfOrigin = firstData?["lga_of_origin"] as? String ?? ""
                            self.serveremploymentDate = firstData?["start_date"] as? String ?? ""
                            self.urlPicture = firstData?["picture_url"] as? String ?? ""
                            self.pin = firstData?["pin"] as? NSNumber ?? 0
                            
                            let companyData = (firstData?["company"] as? [String: AnyObject])?["data"] as? [String: AnyObject]
                            self.serverCompanyId = companyData?["id"] as? NSNumber ?? 0
                            self.minimumTenior = companyData?["minimum_loan_tenor"] as? Int ?? 0
                            self.maximumTenior = companyData?["maximum_loan_tenor"] as? Int ?? 0
                            self.minimumAmount = companyData?["minimum_loan_amount"] as? Int ?? 0
                            self.maximumAmount = companyData?["maximum_loan_amount"] as? Int ?? 0
                            self.interestRate = companyData?["interest_rate"] as? Double ?? 0.0
                            
                            DispatchQueue.main.async() {
                                defaults.set(self.urlPicture, forKey: "UrlProfilePicture")
                                defaults.set(self.pin, forKey: "Pin")
                                defaults.set(self.serverCompanyId, forKey: "CompanyId")
                                defaults.set(self.serverStaffId, forKey: "StaffId")
                                defaults.set(self.serverFullName, forKey: "FullName")
                                defaults.set(self.serverFirstName, forKey: "FirstName")
                                defaults.set(self.serverLastName, forKey: "LastName")
                                defaults.set(self.serverDob, forKey: "DOB")
                                defaults.set(self.serverAddress, forKey: "Address")
                                defaults.set(self.serverJob, forKey: "Job")
                                defaults.set(self.serverTelephone, forKey: "Telephone")
                                defaults.set(self.serverEmail, forKey: "Email")
                                defaults.set(self.serverKinName, forKey: "KinName")
                                defaults.set(self.serverKinPhone, forKey: "KinPhone")
                                defaults.set(self.serverKinAddress, forKey: "KinAddress")
                                defaults.set(self.serverKinRelationship, forKey: "KinRelationship")
                                defaults.set(self.serverSex, forKey: "Sex")
                                defaults.set(self.serverMaritalStatus, forKey: "MaritalStatus")
                                defaults.set(self.serverStateOfOrigin, forKey: "StateOfOrigin")
                                defaults.set(self.serverLgaOfOrigin, forKey: "LgaOfOrigin")
                                defaults.set(self.serveremploymentDate, forKey: "EmploymentDate")
                                defaults.set(self.serverBankName, forKey: "BankName")
                                defaults.set(self.serverBankAccountNo, forKey: "BankAccountNo")
                                defaults.set(self.bvnDob, forKey: "BVNDOB")
                                defaults.set(self.company, forKey: "Company")
                                defaults.set(self.interestRate, forKey: "InterestRate")
                                defaults.set(self.minimumTenior, forKey: "MinTenior")
                                
                                stopSpinner(button: self.proceedButton)
                                if self.pin == 0 {
                                    self.performSegue(withIdentifier: "createPin", sender: self)
                                } else {
                                    self.performSegue(withIdentifier: "pinFound", sender: self)
                                }
                            }
                        }
                    } catch { }
                default: break
                }
            }
        }
        task.resume()
    }
    
    let faqLabel = UILabel()
    let faqDone = UIButton()
    
    @IBAction func faq(_ sender: UIButton) {
        faqLabel.isHidden = false
        faqDone.isHidden = false
        faqLabel.frame = CGRect(x: companyTableViewHolder.frame.origin.x, y: currenSyncLogo.frame.origin.y + currenSyncLogo.frame.size.height, width: companyTableViewHolder.frame.size.width, height: 337)
        faqLabel.text = "CURRENSYNC\nNeed Clarification?\nWe are here for you every working day\nCall us on 0700CURRENSYNC\n(0700 287 7367)"
        faqLabel.numberOfLines = 6
        faqLabel.textColor = UIColor(red: 0.00, green: 0.31, blue: 0.44, alpha: 1.0)
        faqLabel.font = UIFont(name: "Quicksand-Regular", size: 15.0)
        faqLabel.backgroundColor = .white
        faqLabel.textAlignment = .center
        scrollView.addSubview(faqLabel)
        
        faqDone.frame = CGRect(x: faqLabel.frame.origin.x, y: faqLabel.frame.origin.y + (faqLabel.frame.size.height - 40), width: faqLabel.frame.size.width, height: 40)
        faqDone.setTitle("Done", for: .normal)
        faqDone.setTitleColor(UIColor(red: 0.00, green: 0.31, blue: 0.44, alpha: 1.0), for: .normal)
        faqDone.titleLabel?.font = UIFont(name: "Quicksand-Regular", size: 14.0)
        faqDone.backgroundColor = .white
        scrollView.addSubview(faqDone)
        faqDone.addTarget(self, action: #selector(self.faqDoneAction), for: .touchUpInside)
    }
    
    func faqDoneAction() {
        faqLabel.isHidden = true
        faqDone.isHidden = true
    }
    
    @IBAction func companyDoneButton(_ sender: UIButton) {
        companyTableViewHolder.isHidden = true
        self.view.endEditing(true)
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
