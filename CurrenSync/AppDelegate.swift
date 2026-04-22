//
//  AppDelegate.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 16/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import UIKit
import Intercom

var backgroundRestart = 0

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    var timer = Timer()
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplicationLaunchOptionsKey: Any]?) -> Bool {
        Intercom.setApiKey(Config.intercomApiKey, forAppId: Config.intercomAppId)
        return true
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        if backgroundRestart == 0 {
            self.timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: false) { (timer) in
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                self.window?.rootViewController = storyboard.instantiateInitialViewController()
                Intercom.reset()
            }
        }
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        timer.invalidate()
        if backgroundRestart == 1 {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            self.window?.rootViewController = storyboard.instantiateInitialViewController()
            backgroundRestart = 0
        }
    }
}
