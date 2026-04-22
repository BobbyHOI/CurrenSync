//
//  OneClickLendingViewController.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 16/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit

class OneClickLendingViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
}
