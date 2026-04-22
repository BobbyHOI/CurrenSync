//
//  SettingsViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 18/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit
import Intercom

class SettingsViewController: UIViewController {
    
    @IBOutlet weak var fullName: UILabel!
    @IBOutlet weak var companyName: UILabel!
    @IBOutlet weak var profileImage: UIImageView!
    
    var profileImageStore = defaults.string(forKey: "ProfilePicture")!
    var loanStatuses: [String] = []
    var userCompany = defaults.string(forKey: "Company")!
    var companyId = defaults.string(forKey: "CompanyId")!
    var tokenType = defaults.string(forKey: "TokenType")!
    var accessToken = defaults.string(forKey: "TokenAccess")!
    var staffId = defaults.string(forKey: "StaffId")!
    
    var serverFullName = ""
    var serverFirstName = ""
    var serverLastName = defaults.string(forKey: "LastName")!
    var serverSex = ""
    var serverMaritalStatus = ""
    var serverEmail = ""
    var serverDob = defaults.string(forKey: "DOB")!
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
    var bvnDob = ""
    var urlPicture = ""
    var serverStateOfOrigin = ""
    var serverLgaOfOrigin = ""
    
    var interestRate = 0.0
    var minimumTenior = 0
    var maximumTenior = 0
    var minimumAmount = 0
    var maximumAmount = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fullName.text = defaults.string(forKey: "FullName")!
        companyName.text = defaults.string(forKey: "Company")!
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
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
        navBar?.barTintColor = UIColor(red: 0.00, green: 0.38, blue: 0.49, alpha: 1.0)
        navBar?.tintColor = UIColor.white
        navBar?.isTranslucent = false
        
        let moreButton = UIButton(type: .custom)
        moreButton.setTitle("Log Out", for: .normal)
        moreButton.frame = CGRect(x: 0, y: 0, width: 70, height: 40)
        moreButton.addTarget(self, action: #selector(self.moreButtonAction), for: .touchUpInside)
        let item1 = UIBarButtonItem(customView: moreButton)
        navigationItem.setRightBarButton(item1, animated: true)
    }
    
    func moreButtonAction() {
        Intercom.reset()
        let logOut = self.storyboard?.instantiateViewController(withIdentifier: "userRelogin") as! UserReloginViewController
        self.navigationController?.pushViewController(logOut, animated: true)
    }
    
    @IBAction func requestLoan(_ sender: UIButton) {
        self.createUser()
    }
    
    @IBAction func newUser(_ sender: UIButton) {
        resetApp()
    }
    
    @IBAction func help(_ sender: UIButton) {
        Intercom.presentMessenger()
    }
    
    func createUser() {
        let scriptUrl = "\(endPoint)/get-started"
        let urlWithParams = scriptUrl + "?staffId=\(staffId)&lastName=\(serverLastName)&companyName=\(userCompany)"
        let myUrl = NSURL(string: urlWithParams)
        let request = NSMutableURLRequest(url: myUrl! as URL)
        request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let task = URLSession.shared.dataTask(with: request as URLRequest) {
            data, response, error in
            if error != nil {
                DispatchQueue.main.async() {
                    self.displayAlertMessage(userInput: "Please Check Internet Connectivity")
                }
                return
            }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        if let convertedJsonIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            let firstData = convertedJsonIntoDict["data"]
                            self.serverFullName = (firstData?["full_name"] as? String)!
                            self.serverFirstName = (firstData?["first_name"] as? String)!
                            self.staffId = (firstData?["oracle_no"] as? String)!
                            self.serverLastName = (firstData?["last_name"] as? String)!
                            if (firstData?["bvn_dob"] as? String) != nil {
                                self.bvnDob = (firstData?["bvn_dob"] as? String)!
                            }
                            
                            DispatchQueue.main.async() { () -> Void in
                                if self.serverEmail == "" || self.serverMaritalStatus == "" || self.serverDob == "" {
                                    self.profileUpdate()
                                } else {
                                    if self.loanStatuses.isEmpty || self.loanStatuses[0] == "0" || self.loanStatuses[0] == "3" {
                                        self.performSegue(withIdentifier: "settingToLoanRequest", sender: self)
                                    } else {
                                        self.displayAlertMessage(userInput: "Loan Active Cannot Request")
                                    }
                                }
                            }
                        }
                    } catch {
                        // Handle parsing error
                    }
                case 404:
                    DispatchQueue.main.async() {
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        self.displayAlertMessage(userInput: "An Error Occurred Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func profileUpdate() {
        let update = UIAlertController(title: "Update Profile", message: "Please Update Profile To Request A Loan", preferredStyle: .alert)
        update.addAction(UIAlertAction(title: "Update", style: .default, handler: { _ in
            self.profileUpdateApproved()
        }))
        update.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
        self.present(update, animated: true, completion: nil)
    }
    
    func profileUpdateApproved() {
        self.performSegue(withIdentifier: "settingsToUpdate", sender: self)
    }
    
    func resetApp() {
        let resetConfirm = UIAlertController(title: "New User Confirmation", message: "Are You Sure You Want To Sign In As A New User", preferredStyle: .alert)
        resetConfirm.addAction(UIAlertAction(title: "Ok", style: .default, handler: { _ in
            self.resetAppTrue()
        }))
        resetConfirm.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
        self.present(resetConfirm, animated: true, completion: nil)
    }
    
    func resetAppTrue() {
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
        UserDefaults.standard.synchronize()
        UserDefaults.standard.setIsLoggedIn(value: false)
        UserDefaults.standard.setFirstAppRun(check: 0)
        performSegue(withIdentifier: "resetApp", sender: self)
    }
    
    func displayAlertMessage(userInput: String) {
        let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
