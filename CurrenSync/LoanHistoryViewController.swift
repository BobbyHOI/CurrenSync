//
//  LoanHistoryViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 19/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class LoanHistoryViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var loanHistoryTableView: UITableView!
    
    var defaults = UserDefaults.standard
    var arrayPopulator = 0
    let cellIdentifier = "CellIdentifierLoanHistory"
    
    var loanAmounts: [String] = []
    var loanStatuses: [String] = []
    var loanStatusesText: [String] = []
    var purposeArray: [String] = []
    var loanBegin: [String] = []
    var loanStop: [String] = []
    var mRepaymentArray: [String] = []
    var tRepaymentArray: [String] = []
    
    var staffId = ""
    var userCompany = ""
    var companyId = ""
    var tokenType = ""
    var accessToken = ""
    
    var apiPurposeArray: [String] = []
    var statusArray: [String] = []
    var apiAmountArray: [String] = []
    var apiLoanStart: [String] = []
    var apiLoanEnd: [String] = []
    var apiMonthlyRepayment: [String] = []
    var apiTotalRepayment: [String] = []
    
    var icons: [String] = []
    var refreshControl = UIRefreshControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        self.refreshControl.addTarget(self, action: #selector(refresh(sender:)), for: .valueChanged)
        self.loanHistoryTableView?.addSubview(refreshControl)
        
        self.extendedLayoutIncludesOpaqueBars = true
        self.navigationItem.setHidesBackButton(false, animated: false)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let navBar = self.navigationController?.navigationBar
        self.navigationItem.title = "Loan History"
        navBar?.barTintColor = UIColor.lightGray
        navBar?.tintColor = UIColor.darkGray
        navBar?.isTranslucent = false
        navBar?.titleTextAttributes = [NSForegroundColorAttributeName: UIColor.gray]
        
        staffId = defaults.string(forKey: "StaffId")!
        companyId = defaults.string(forKey: "CompanyId")!
        tokenType = defaults.string(forKey: "TokenType")!
        accessToken = defaults.string(forKey: "TokenAccess")!
        
        loanAmounts = defaults.stringArray(forKey: "LoanAmount")!
        loanStatuses = defaults.stringArray(forKey: "LoanStatuses")!
        purposeArray = defaults.stringArray(forKey: "LoanPurpose")!
        loanBegin = defaults.stringArray(forKey: "LoanStart")!
        loanStop = defaults.stringArray(forKey: "LoanEnd")!
        mRepaymentArray = defaults.stringArray(forKey: "LoanMonthlyRepayment")!
        tRepaymentArray = defaults.stringArray(forKey: "LoanTotalRepayment")!
        
        setIconArray(arrayPopulator: arrayPopulator)
        setStatusTextArray(arrayPopulator: arrayPopulator)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.extendedLayoutIncludesOpaqueBars = true
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        let navBar = self.navigationController?.navigationBar
        navBar?.barTintColor = UIColor.lightGray
        navBar?.tintColor = UIColor.white
        navBar?.isTranslucent = false
        
        let moreButton = UIButton(type: .custom)
        moreButton.setImage(UIImage(named: "home"), for: .normal)
        moreButton.frame = CGRect(x: 0, y: 0, width: 30, height: 20)
        moreButton.imageView?.contentMode = UIViewContentMode.scaleAspectFit
        moreButton.addTarget(self, action: #selector(LoanHistoryViewController.moreButtonAction), for: .touchUpInside)
        let item1 = UIBarButtonItem(customView: moreButton)
        navigationItem.setRightBarButton(item1, animated: false)
        
        setIconArray(arrayPopulator: arrayPopulator)
        setStatusTextArray(arrayPopulator: arrayPopulator)
    }
    
    func refresh(sender: AnyObject) {
        self.getLoanHistory()
    }
    
    func moreButtonAction() {
        let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "home") as! HomeViewController
        self.navigationController?.pushViewController(homeVC, animated: true)
    }
    
    func setIconArray(arrayPopulator: Int) {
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
    
    func setStatusTextArray(arrayPopulator: Int) {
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
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return purposeArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier, for: indexPath)
        let loanDisplay = purposeArray[indexPath.row]
        let statusDisplay = loanStatusesText[indexPath.row]
        let loanBeginDisplay = loanBegin[indexPath.row]
        let amountDisplay = loanAmounts[indexPath.row]
        let loanEndDisplay = loanStop[indexPath.row]
        
        let cellText = "₦\(amountDisplay)\n\(statusDisplay) - \(loanBeginDisplay) - \(loanEndDisplay)"
        let stringOne = "\(loanDisplay)"
        let stringTwo = "\(statusDisplay)"
        let stringThree = "\(loanBeginDisplay) - \(loanEndDisplay)"
        
        let range = (cellText as NSString).range(of: stringOne)
        let range2 = (cellText as NSString).range(of: stringTwo)
        let range3 = (cellText as NSString).range(of: stringThree)
        
        let attributedText = NSMutableAttributedString.init(string: cellText)
        attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.black, range: range)
        attributedText.addAttribute(NSFontAttributeName, value: UIFont(name: "Quicksand-Regular", size: 12.0)!, range: range2)
        
        if stringTwo == "Pending" {
            attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.brown, range: range2)
        } else if stringTwo == "Declined" {
            attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.red, range: range2)
        } else {
            attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.green, range: range2)
        }
        
        attributedText.addAttribute(NSFontAttributeName, value: UIFont(name: "Quicksand-Regular", size: 12.0)!, range: range3)
        attributedText.addAttribute(NSForegroundColorAttributeName, value: UIColor.black, range: range3)
        
        cell.textLabel?.attributedText = attributedText
        cell.detailTextLabel?.text = loanBeginDisplay
        cell.imageView?.image = UIImage(named: icons[indexPath.row])
        
        let itemSize: CGSize = CGSize(width: 43, height: 43)
        UIGraphicsBeginImageContextWithOptions(itemSize, false, UIScreen.main.scale)
        let imageRect = CGRect(x: 0, y: 0, width: itemSize.width, height: itemSize.height)
        cell.imageView!.image?.draw(in: imageRect)
        cell.imageView!.image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        let selectedView = UIView()
        selectedView.backgroundColor = UIColor(red: 0.31, green: 0.69, blue: 0.81, alpha: 1.0)
        cell.selectedBackgroundView = selectedView
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.contentView.backgroundColor = UIColor.init(white: 0.76, alpha: 0)
        cell.detailTextLabel?.textColor = UIColor.black
        cell.textLabel?.numberOfLines = 2
        cell.detailTextLabel!.textAlignment = NSTextAlignment.right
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
                    self.refreshControl.endRefreshing()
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
                                self.refreshControl.endRefreshing()
                                self.viewDidLoad()
                                self.viewWillAppear(true)
                                self.loanHistoryTableView.reloadData()
                            }
                        }
                    } catch {
                        // Handle parsing error
                    }
                case 404:
                    DispatchQueue.main.async() {
                        self.refreshControl.endRefreshing()
                        self.displayAlertMessage(userInput: "User not found. Please check Details")
                    }
                case 500:
                    DispatchQueue.main.async() {
                        self.refreshControl.endRefreshing()
                        self.displayAlertMessage(userInput: "Server Error Please Try Again")
                    }
                default:
                    DispatchQueue.main.async() {
                        self.refreshControl.endRefreshing()
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func displayAlertMessage(userInput: String) {
        let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
