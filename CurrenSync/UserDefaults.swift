//
//  UserDefaults.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 06/02/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import Foundation

extension UserDefaults {
    func setIsLoggedIn(value: Bool) {
        set(value, forKey: "isLoggedIn")
        synchronize()
    }
    
    func isLoggedIn() -> Bool {
        return bool(forKey: "isLoggedIn")
    }
    
    func firstAppRun() -> Int {
        return integer(forKey: "firstAppRun")
    }
    
    func setFirstAppRun(check: Int) {
        set(check, forKey: "firstAppRun")
        synchronize()
    }
}
