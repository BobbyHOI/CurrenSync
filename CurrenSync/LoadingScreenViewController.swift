//
//  LoadingScreenViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 16/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

// Endpoints are now managed in Config.swift
var tokenPassword = Config.tokenPassword

class LoadingScreenViewController: UIViewController {
    
    var timer = Timer()
    var defaults = UserDefaults.standard
    var appVersion = "1"
    var apiAppVersion = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        accessApiToken()
    }
    
    func checkLoggedIn() -> Bool {
        return UserDefaults.standard.isLoggedIn()
    }
    
    func checkFirstRun() -> Int {
        return UserDefaults.standard.firstAppRun()
    }
    
    var grantType = "password"
    var clientSecret = Config.clientSecret
    var username = Config.serviceUsername
    var password = tokenPassword
    var scope = Config.oauthScope
    var clientId = Config.clientId
    
    var tokenType = ""
    var tokenExpiration: NSNumber!
    var accessToken = ""
    
    var banks: [String] = []
    var companies: [String] = []
    var loanPurposes: [String] = []
    
    func accessApiToken() {
        let url = NSURL(string: "\(endPointToken)/oauth/token")
        let session = URLSession.shared
        let request = NSMutableURLRequest(url: url! as URL)
        request.httpMethod = "POST"
        let paramString = "grant_type=\(grantType)&client_secret=\(clientSecret)&username=\(username)&password=\(password)&scope=\(scope)&client_id=\(clientId)"
        request.httpBody = paramString.data(using: String.Encoding.utf8)
        
        let task = session.dataTask(with: request as URLRequest) { (data, response, error) in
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
                        if let tokenData = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            self.tokenType = (tokenData["token_type"] as? String)!
                            self.tokenExpiration = (tokenData["expires_in"] as? NSNumber)!
                            self.accessToken = (tokenData["access_token"] as? String)!
                            DispatchQueue.main.async() { () -> Void in
                                self.defaults.set(self.tokenType, forKey: "TokenType")
                                self.defaults.set(self.tokenExpiration, forKey: "TokenExpiration")
                                self.defaults.set(self.accessToken, forKey: "TokenAccess")
                                self.getBanks()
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
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func getBanks() {
        let scriptUrl = "\(endPoint)/banks"
        let myUrl = NSURL(string: scriptUrl)
        let request = NSMutableURLRequest(url: myUrl! as URL)
        request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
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
                        if let convertedIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            if let bankData = convertedIntoDict["data"] as? [[String: AnyObject]] {
                                self.banks.removeAll()
                                for values in bankData {
                                    if let bankName = values["name"] as? String {
                                        self.banks.append(bankName)
                                    }
                                }
                            }
                            DispatchQueue.main.async() { () -> Void in
                                self.defaults.set(self.banks, forKey: "Banks")
                                self.getLoanPurposes()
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
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func getLoanPurposes() {
        let scriptUrl = "\(endPoint)/loanpurposes"
        let myUrl = NSURL(string: scriptUrl)
        let request = NSMutableURLRequest(url: myUrl! as URL)
        request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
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
                        if let convertedIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            if let purposeData = convertedIntoDict["data"] as? [[String: AnyObject]] {
                                self.loanPurposes.removeAll()
                                for values in purposeData {
                                    if let purpose = values["name"] as? String {
                                        self.loanPurposes.append(purpose)
                                    }
                                }
                            }
                            DispatchQueue.main.async() { () -> Void in
                                self.defaults.set(self.loanPurposes, forKey: "LoanPurposes")
                                self.getCompanies()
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
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func getCompanies() {
        let scriptUrl = "\(endPoint)/companies"
        let myUrl = NSURL(string: scriptUrl)
        let request = NSMutableURLRequest(url: myUrl! as URL)
        request.httpMethod = "GET"
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request as URLRequest) { (data, response, error) in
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
                        if let convertedIntoDict = try JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: AnyObject] {
                            if let companiesData = convertedIntoDict["data"] as? [[String: AnyObject]] {
                                self.companies.removeAll()
                                for values in companiesData {
                                    if let companyName = values["company_name"] as? String {
                                        self.companies.append(companyName)
                                    }
                                }
                            }
                            DispatchQueue.main.async() { () -> Void in
                                self.defaults.set(self.companies, forKey: "Companies")
                                if self.checkFirstRun() == 0 {
                                    self.timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { _ in
                                        self.performSegue(withIdentifier: "firstTimeUser", sender: self)
                                    }
                                } else {
                                    self.timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { _ in
                                        self.performSegue(withIdentifier: "loggedInPreviously", sender: self)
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
                        self.displayAlertMessage(userInput: "An Error Occured Please Try Again")
                    }
                }
            }
        }
        task.resume()
    }
    
    func pleaseUpdateApplication() {
        let alert = UIAlertController(title: "Alert", message: "New Version Available Please Update Application", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "update", style: .default, handler: { _ in
            self.updateApplication()
        }))
        alert.addAction(UIAlertAction(title: "cancel", style: .default, handler: { _ in
            self.cancelUpdate()
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    func updateApplication() {
        if let url = URL(string: "CurrenSyncapp URL"), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    func cancelUpdate() {
        backgroundRestart = 1
        UIControl().sendAction(#selector(URLSessionTask.suspend), to: UIApplication.shared, for: nil)
    }
    
    func displayAlertMessage(userInput: String) {
        let alert = UIAlertController(title: "Alert", message: userInput, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}
