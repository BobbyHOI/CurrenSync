//
//  HomeViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 18/01/2017.
//  Copyright © 2017 Bobby Laleye. All rights reserved.
//

import UIKit
import Intercom

class HomeViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var fullName: UILabel!
    @IBOutlet weak var company: UILabel!
    @IBOutlet weak var currentLoanAmount: UILabel!
    @IBOutlet weak var loanActive: UILabel!
    
    @IBOutlet weak var loanHistory: UITableView!
    
    @IBOutlet weak var currenSyncLoanRequestDetails: UILabel!
    
    @IBOutlet weak var profileImage: UIImageView!
    
    @IBOutlet weak var loanRequestView: UIView!
    
    var loanActiveChecker = false
    var arrayPopulator = 0
    let cellIdentifier = "CellIdentifier"
    
    var loanAmounts : [String] = []
    var loanStatuses : [String] = []
    var loanStatusesText : [String] = []
    var purposeArray : [String] = []
    var loanBegin : [String] = []
    var loanStop : [String] = []
    var mRepaymentArray : [String] = []
    var tRepaymentArray : [String] = []
    var icons : [String] = []
    
    var staffId = ""
    var userCompany = ""
    var companyId = defaults.string(forKey: "CompanyId")!
    var tokenType = defaults.string(forKey: "TokenType")!
    var accessToken = defaults.string(forKey: "TokenAccess")!
    
    var apiPurposeArray : [String] = []
    var statusArray: [String] = []
    var apiAmountArray : [String] = []
    var apiLoanStart : [String] = []
    var apiLoanEnd : [String] = []
    var apiMonthlyRepayment : [String] = []
    var apiTotalRepayment : [String] = []
    
    var serverFullName = ""
    var serverFirstName = ""
    var serverLastName = ""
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
    
    var intercomLoggedIn = true
    var profileImageStore = defaults.string(forKey: "ProfilePicture")!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        UserDefaults.standard.setIsLoggedIn(value: true)
        UserDefaults.standard.setFirstAppRun(check: 1)
        serverLastName = defaults.string(forKey: "LastName")!
        staffId = defaults.string(forKey: "StaffId")!
        userCompany = defaults.string(forKey: "Company")!
        
        fullName.text = defaults.string(forKey: "FullName")!
        company.text = defaults.string(forKey: "Company")!
        loanAmounts = defaults.stringArray(forKey:"LoanAmount")!
        loanStatuses = defaults.stringArray(forKey:"LoanStatuses")!
        purposeArray = defaults.stringArray(forKey: "LoanPurpose")!
        loanBegin = defaults.stringArray(forKey: "LoanStart")!
        loanStop = defaults.stringArray(forKey: "LoanEnd")!
        mRepaymentArray = defaults.stringArray(forKey: "LoanMonthlyRepayment")!
        tRepaymentArray = defaults.stringArray(forKey: "LoanTotalRepayment")!
        
        firstTimeUser()
        setIconArray(arrayPopulator: arrayPopulator)
        setStatusTextArray(arrayPopulator: arrayPopulator)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if intercomLoggedIn == true {
            Intercom.registerUser(withUserId: staffId)
            Intercom.updateUser(attributes: ["companies" :userCompany])
        }
        
        let profilePicture = defaults.object(forKey:"ProfilePictureData")
        if profilePicture == nil {
            profileImage.image = UIImage(named: profileImageStore)
        } else {
            profileImage.image = UIImage(data: profilePicture as! Data)
        }
        
        self.profileImage.contentMode = .scaleAspectFill
        self.profileImage.layer.cornerRadius = self.profileImage.frame.size.width / 2;
        self.profileImage.clipsToBounds = true
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        firstTimeUser()
    }
    
    func firstTimeUser(){
        if loanStatuses.count == 0 || loanAmounts.count == 0 {
            currenSyncLoanRequestDetails.isHidden = false
            loanHistory.isHidden = true
        } else {
            loanActiveOrNot()
        }
    }
    
    func loanActiveOrNot(){
        currenSyncLoanRequestDetails.isHidden = true
        loanHistory.isHidden = false
        
        if loanStatuses.contains("5") || loanStatuses.contains("2") || loanStatuses.contains("1") {
            loanActiveChecker = true
        } else {
            loanActiveChecker = false
        }
        
        if loanActiveChecker == true {
            currentLoanMutableStrng(currentLoanStringTwo: loanAmounts[0])
            loanActive.text = "ACTIVE"
        } else {
            currentLoanMutableStrng(currentLoanStringTwo: "0.00")
            loanActive.text = "NOT ACTIVE"
        }
    }
    
    func currentLoanMutableStrng(currentLoanStringTwo:String){
        let currentLoanStringOne = "₦"
        let currentLoan = currentLoanStringOne + currentLoanStringTwo
        let currentLoanRange = (currentLoan as NSString).range(of: currentLoanStringOne)
        let currentLoanRange2 = (currentLoan as NSString).range(of: currentLoanStringTwo)
        let currentLoanAttributedText = NSMutableAttributedString.init(string: currentLoan)
        currentLoanAttributedText.addAttribute(NSFontAttributeName, value: UIFont.systemFont(ofSize:17), range: currentLoanRange)
        currentLoanAttributedText.addAttribute(NSFontAttributeName, value: UIFont.systemFont(ofSize:40), range: currentLoanRange2)
        currentLoanAmount.attributedText = currentLoanAttributedText
    }
    
    func setIconArray(arrayPopulator:Int){
        var indexCount = arrayPopulator
        icons.removeAll()
        while indexCount <= loanStatuses.count - 1 {
            if loanStatuses[indexCount] == "5" {
                icons.append("Hand_icon.png")
            } else if loanStatuses[indexCount] == "0" {
                icons.append("Decline_icon.png")
            } else {
                icons.append("Completed_icon.png")
            }
            indexCount = indexCount + 1
        }
    }
    
    func setStatusTextArray(arrayPopulator:Int){
        var indexCount = arrayPopulator
        loanStatusesText.removeAll()
        while indexCount <= loanStatuses.count - 1 {
            if loanStatuses[indexCount] == "5" {
                loanStatusesText.append("Pending")
            } else if loanStatuses[indexCount] == "2" {
                loanStatusesText.append("Approved")
            } else if loanStatuses[indexCount] == "1" {
                loanStatusesText.append("Disbursed")
            } else if loanStatuses[indexCount] == "0" {
                loanStatusesText.append("Declined")
            } else if loanStatuses[indexCount] == "3" {
                loanStatusesText.append("Completed")
            }
            indexCount = indexCount + 1
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int { return 1 }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        var tableViewDisplay = 0
        if purposeArray.count <= 3 { tableViewDisplay = purposeArray.count } else { tableViewDisplay = 3 }
        return tableViewDisplay
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        let statusDisplay = loanStatusesText[indexPath.row]
        let loanBeginDisplay = loanBegin[indexPath.row]
        let amountDisplay = loanAmounts[indexPath.row]
        let loanEndDisplay = loanStop[indexPath.row]
        let cellText = "₦\(amountDisplay)\n\(statusDisplay) - \(loanBeginDisplay) - \(loanEndDisplay)"
        let stringOne = "₦\(amountDisplay)"
        let stringTwo = "\(statusDisplay)"
        let stringThree = "- \(loanBeginDisplay) - \(loanEndDisplay)"
        let range = (cellText as NSString).range(of: stringOne); let range2 = (cellText as NSString).range(of: stringTwo); let range3 = (cellText as NSString).range(of: stringThree)
        let attributedText = NSMutableAttributedString.init(string: cellText)
        attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.white , range: range)
        attributedText.addAttribute(NSFontAttributeName, value: UIFont(name: "Quicksand-Regular", size: 11.0)!, range: range2)
        if stringTwo == "Pending" { attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.brown , range: range2) }
        else if stringTwo == "Declined" { attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.red , range: range2) }
        else { attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.green , range: range2) }
        attributedText.addAttribute(NSFontAttributeName, value: UIFont(name: "Quicksand-Regular", size: 11.0)!, range: range3)
        attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.white , range: range3)
        cell.textLabel?.numberOfLines = 2
        cell.textLabel?.attributedText = attributedText
        cell.detailTextLabel?.text = loanBeginDisplay
        cell.imageView?.image = UIImage(named: icons[indexPath.row])
        let itemSize:CGSize = CGSize(width: 43,height: 43)
        UIGraphicsBeginImageContextWithOptions(itemSize, false, UIScreen.main.scale)
        let imageRect = CGRect(x: 0,y: 0,width: itemSize.width,height: itemSize.height)
        cell.imageView!.image?.draw(in: imageRect)
        cell.imageView!.image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        let selectedView = UIView()
        selectedView.backgroundColor = UIColor(red:0.31, green:0.69, blue:0.81, alpha:1.0)
        cell.selectedBackgroundView = selectedView
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { self.performSegue(withIdentifier: "viewAllLoans", sender: self) }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.contentView.backgroundColor = UIColor.init(white: 0.76, alpha: 0)
        cell.detailTextLabel?.textColor = UIColor.white
        cell.detailTextLabel?.font = UIFont(name: (cell.textLabel?.font.fontName)!, size:12)
        cell.textLabel?.numberOfLines = 2
        cell.detailTextLabel!.textAlignment = NSTextAlignment.right
    }
    
    @IBAction func loanRequest(_ sender: UIButton) { self.createUser() }
    @IBAction func refreshLoans(_ sender: UIButton) { self.getLoanHistory() }
    
    let noRequest = UILabel()
    func displayRunningLoanMessage(){
        noRequest.frame = loanRequestView.frame
        noRequest.backgroundColor = UIColor.red
        noRequest.numberOfLines = 2
        noRequest.text = "Loan Currently Running\nYou Cannot Request A Loan"
        noRequest.textColor = UIColor.white
        noRequest.font = UIFont(name: "Quicksand-Bold", size: 16.0)
        noRequest.textAlignment = .center
        noRequest.alpha = 1.0
        self.view.addSubview(noRequest)
        UILabel.animate(withDuration: 4, animations: { self.noRequest.alpha = 0.0 })
    }
    
    func createUser(){
        let scriptUrl = "\(endPoint)/get-started"
        let urlWithParams = scriptUrl + "?staffId=\(staffId)&lastName=\(serverLastName)&companyName=\(userCompany)"
        let myUrl = NSURL(string: urlWithParams); let request = NSMutableURLRequest(url:myUrl! as URL); request.httpMethod = "POST"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let task = URLSession.shared.dataTask(with: request as URLRequest){ data, response, error in
            if error != nil { DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "Please Check Internet Connectivity") }; return }
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        if let convertedJsonIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String:AnyObject] {
                            let firstData = convertedJsonIntoDict["data"]
                            self.serverFullName = (firstData?["full_name"] as? String)!
                            self.serverFirstName = (firstData?["first_name"] as? String)!
                            self.staffId = (firstData?["oracle_no"] as? String)!
                            self.serverAddress = (firstData?["address_line1"] as? String)!
                            self.serverJob = (firstData?["current_job_title"] as? String)!
                            self.serverLastName = (firstData?["last_name"] as? String)!
                            if (firstData?["bvn_dob"] as? String) != nil{ self.bvnDob = (firstData?["bvn_dob"] as? String)! }
                            if (firstData?["telephone"] as? String) != nil{ if (firstData?["telephone"] as? String) != "NULL"{ self.serverTelephone = (firstData?["telephone"] as? String)! } }
                            if (firstData?["email"] as? String) != nil{ self.serverEmail = (firstData?["email"] as? String)! }
                            if (firstData?["kin_name"] as? String) != nil{ self.serverKinName = (firstData?["kin_name"] as? String)! }
                            if (firstData?["kin_phone"] as? String) != nil{ self.serverKinPhone = (firstData?["kin_phone"] as? String)! }
                            if (firstData?["kin_address"] as? String) != nil{ self.serverKinAddress = (firstData?["kin_address"] as? String)! }
                            if (firstData?["kin_relationship"] as? String) != nil{ self.serverKinRelationship = (firstData?["kin_relationship"] as? String)! }
                            if (firstData?["sex"] as? String) != nil{ self.serverSex = (firstData?["sex"] as? String)! }
                            if (firstData?["marital_status"] as? String) != nil{ self.serverMaritalStatus = (firstData?["marital_status"] as? String)! }
                            if (firstData?["state_of_origin"] as? String) != nil{ self.serverStateOfOrigin = (firstData?["state_of_origin"] as? String)! }
                            if (firstData?["lga_of_origin"] as? String) != nil{ self.serverLgaOfOrigin = (firstData?["lga_of_origin"] as? String)! }
                            if (firstData?["start_date"] as? String) != nil{ self.serveremploymentDate = (firstData?["start_date"] as? String)! }
                            if (firstData?["picture_url"] as? String) != nil{ self.urlPicture = (firstData?["picture_url"] as? String)! }
                            let secondData = (firstData?["company"] as? [String:AnyObject])!; let thirdData = secondData["data"]
                            self.minimumTenior = (thirdData?["minimum_loan_tenor"] as? Int)!; self.maximumTenior = (thirdData?["maximum_loan_tenor"] as? Int)!
                            self.minimumAmount = (thirdData?["minimum_loan_amount"] as? Int)!; self.maximumAmount = (thirdData?["maximum_loan_amount"] as? Int)!
                            self.interestRate = (thirdData?["interest_rate"] as? Double)!
                            DispatchQueue.main.async() { () -> Void in
                                defaults.set(self.urlPicture, forKey: "UrlProfilePicture"); defaults.set(self.staffId, forKey: "StaffId")
                                defaults.set(self.serverFullName, forKey: "FullName"); defaults.set(self.serverFirstName, forKey: "FirstName")
                                defaults.set(self.serverLastName, forKey: "LastName"); defaults.set(self.serverDob, forKey: "DOB")
                                defaults.set(self.serverAddress, forKey: "Address"); defaults.set(self.serverJob, forKey: "Job")
                                defaults.set(self.serverTelephone, forKey: "Telephone"); defaults.set(self.serverEmail, forKey: "Email")
                                defaults.set(self.serverKinName, forKey: "KinName"); defaults.set(self.serverKinPhone, forKey: "KinPhone")
                                defaults.set(self.serverKinAddress, forKey: "KinAddress"); defaults.set(self.serverKinRelationship, forKey: "KinRelationship")
                                defaults.set(self.serverSex, forKey: "Sex"); defaults.set(self.serverMaritalStatus, forKey: "MaritalStatus")
                                defaults.set(self.serverStateOfOrigin, forKey: "StateOfOrigin"); defaults.set(self.serverLgaOfOrigin, forKey: "LgaOfOrigin")
                                defaults.set(self.serveremploymentDate, forKey: "EmploymentDate"); defaults.set(self.serverBankName, forKey: "BankName")
                                defaults.set(self.serverBankAccountNo, forKey: "BankAccountNo"); defaults.set(self.userCompany, forKey: "Company")
                                defaults.set(self.interestRate, forKey: "InterestRate"); defaults.set(self.minimumTenior, forKey: "MinTenior")
                                defaults.set(self.maximumTenior, forKey: "MaxTenior"); defaults.set(self.maximumAmount, forKey: "MaxAmount")
                                defaults.set(self.minimumAmount, forKey: "MinAmount")
                                if self.serverKinName == "" || self.serverKinPhone == "" || self.serverKinAddress == "" || self.serverKinRelationship == "" || self.serverEmail == "" || self.serverMaritalStatus == "" || self.serverSex == "" || self.serverTelephone == "" || self.serverAddress == "" || self.serverDob == "" { self.performSegue(withIdentifier: "homeToInfoUpdate", sender: self) } 
                                else { if self.loanStatuses.isEmpty { self.performSegue(withIdentifier: "requestLoan", sender: self) } 
                                       else { if self.loanStatuses[0] == "0" || self.loanStatuses[0] == "3" { self.performSegue(withIdentifier: "requestLoan", sender: self) } 
                                              else { self.displayRunningLoanMessage() } } }
                            }
                        }
                    } catch { }
                case 404: DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "User not found. Please check Details") }
                case 500: DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "Server Error Please Try Again") }
                default: DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "An Error Occured Please Try Again") }
                }
            }
        }
        task.resume()
    }
    
    func getLoanHistory (){
        let scriptUrl = "\(endPoint)/admin/cashrequests"; let urlWithParams = scriptUrl + "/company/\(companyId)/staff/\(staffId)"
        let myUrl = NSURL(string: urlWithParams); let request = NSMutableURLRequest(url:myUrl! as URL); request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        let task = URLSession.shared.dataTask(with: request as URLRequest){ data, response, error in
            if error != nil { DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "Please Check Internet Connectivity") }; return }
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
                                defaults.set(self.apiPurposeArray, forKey: "LoanPurpose"); defaults.set(self.statusArray, forKey: "LoanStatuses")
                                defaults.set(self.apiAmountArray, forKey: "LoanAmount"); defaults.set(self.apiLoanStart, forKey: "LoanStart")
                                defaults.set(self.apiLoanEnd, forKey: "LoanEnd"); defaults.set(self.apiMonthlyRepayment, forKey: "LoanMonthlyRepayment")
                                defaults.set(self.apiTotalRepayment, forKey: "LoanTotalRepayment")
                            }
                        }
                    } catch { }
                case 404: DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "User not found. Please check Details") }
                case 500: DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "Server Error Please Try Again") }
                default: DispatchQueue.main.async(){ self.displayAlertMessage(userInput: "An Error Occured Please Try Again") }
                }
            }
        }
        task.resume()
    }
    
    let alertLabel = UILabel(); let xButton = UIButton()
    func displayAlertMessage(userInput:String){
        alertLabel.alpha = 1.0; alertLabel.frame = CGRect(x:0,y:UIApplication.shared.statusBarFrame.height,width:view.frame.size.width,height:45)
        alertLabel.backgroundColor = UIColor.red; alertLabel.text = userInput; alertLabel.textAlignment = NSTextAlignment.left
        alertLabel.textColor = UIColor.white; alertLabel.font = UIFont(name: "Quicksand-Regular", size: 15.0)
        xButton.isHidden = false; xButton.center = alertLabel.center; xButton.frame =  CGRect(x:0,y:UIApplication.shared.statusBarFrame.height ,width:view.frame.size.width - 10,height:alertLabel.frame.size.height)
        xButton.contentHorizontalAlignment = .right; xButton.addTarget(self, action:  #selector(self.xButtonAction), for: .touchUpInside)
        xButton.backgroundColor = UIColor.clear; xButton.setTitle("X", for: .normal); xButton.titleLabel?.font = UIFont(name: "Quicksand-Bold", size: 15.0)
        self.view.addSubview(alertLabel); self.view.addSubview(xButton)
    }
    func xButtonAction(){ UILabel.animate(withDuration: 1.5, animations: { self.alertLabel.alpha = 0.0 }); xButton.isHidden = true }
}
