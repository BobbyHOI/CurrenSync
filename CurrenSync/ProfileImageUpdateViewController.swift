//
//  ProfileImageUpdateViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 24/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class ProfileImageUpdateViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var profileImage: UIImageView!
    
    var staffId = ""
    var companyId = ""
    let profileImageStore = defaults.string(forKey: "ProfilePicture")!
    var tokenType = defaults.string(forKey: "TokenType")!
    var accessToken = defaults.string(forKey: "TokenAccess")!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        staffId = defaults.string(forKey: "StaffId")!
        companyId = defaults.string(forKey: "CompanyId")!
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let moreButton = UIButton(type: .custom)
        moreButton.titleLabel!.adjustsFontSizeToFitWidth = true
        moreButton.setTitle("Save", for: .normal)
        moreButton.frame = CGRect(x: 0, y: 0, width: 40, height: 40)
        moreButton.addTarget(self, action: #selector(self.saveButtonAction), for: .touchUpInside)
        let item1 = UIBarButtonItem(customView: moreButton)
        navigationItem.setRightBarButton(item1, animated: true)
    }
    
    @IBAction func camera(_ sender: UIButton) {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let imagePicker = UIImagePickerController()
            imagePicker.delegate = self
            imagePicker.sourceType = .camera
            imagePicker.allowsEditing = false
            self.present(imagePicker, animated: true, completion: nil)
        } else {
            noCamera()
        }
    }
    
    func noCamera() {
        let alertVC = UIAlertController(title: "No Camera", message: "Sorry, this device has no camera", preferredStyle: .alert)
        alertVC.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alertVC, animated: true, completion: nil)
    }
    
    @IBAction func photoLibrary(_ sender: UIButton) {
        if UIImagePickerController.isSourceTypeAvailable(.photoLibrary) {
            let imagePicker = UIImagePickerController()
            imagePicker.delegate = self
            imagePicker.sourceType = .photoLibrary
            imagePicker.allowsEditing = true
            self.present(imagePicker, animated: true, completion: nil)
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [String: Any]) {
        let chosenImage = info[UIImagePickerControllerOriginalImage] as! UIImage
        profileImage.image = chosenImage
        self.dismiss(animated: true, completion: nil)
    }
    
    func saveimage() {
        let url = NSURL(string: "\(endPoint)/admin/profile/\(staffId)/company/\(companyId)/update-profile-picture")
        let request = NSMutableURLRequest(url: url! as URL)
        request.addValue("\(tokenType) \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpMethod = "POST"
        let boundary = generateBoundaryString()
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if (profileImage.image == nil) { return }
        let image_data = UIImageJPEGRepresentation(profileImage.image!, 0.6)
        if (image_data == nil) { return }
        
        var body = Data()
        let fname = "profile_picture.jpg"
        let mimetype = "image/jpg"
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition:form-data; name=\"image\"; filename=\"\(fname)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimetype)\r\n\r\n".data(using: .utf8)!)
        body.append(image_data!)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body as Data
        
        let session = URLSession.shared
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
                    DispatchQueue.main.async() { () -> Void in
                        let alert = UIAlertController(title: "Success", message: "Your Profile Picture has been Updated", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        self.present(alert, animated: true, completion: nil)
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
    
    func generateBoundaryString() -> String {
        return "Boundary-\(NSUUID().uuidString)"
    }
    
    func saveButtonAction() {
        saveimage()
        let imageData = UIImageJPEGRepresentation(profileImage.image!, 0.6)
        defaults.set(imageData, forKey: "ProfilePictureData")
    }
    
    let alertLabel = UILabel()
    let xButton = UIButton()
    
    func displayAlertMessage(userInput: String) {
        alertLabel.alpha = 1.0
        alertLabel.frame = CGRect(x: 0, y: UIApplication.shared.statusBarFrame.height + self.navigationController!.navigationBar.frame.height, width: view.frame.size.width, height: 45)
        alertLabel.backgroundColor = UIColor.red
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
