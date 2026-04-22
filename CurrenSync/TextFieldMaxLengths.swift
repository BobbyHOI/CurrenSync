//
//  TextFieldMaxLengths.swift
//  CurrenSync
//
//  Created by Bobby Laleye on 16/01/2018.
//  Copyright © 2018 Bobby Laleye. All rights reserved.
//

import Foundation
import UIKit

private var maxLengths = [UITextField: Int]()

extension UITextField {
    @IBInspectable var MaxLength: Int {
        get {
            guard let length = maxLengths[self] else {
                return Int.max
            }
            return length
        }
        set {
            maxLengths[self] = newValue
            addTarget(self, action: #selector(limitLength), for: .editingChanged)
        }
    }
    
    func limitLength(textField: UITextField) {
        guard let prospectiveText = textField.text, prospectiveText.characters.count > MaxLength else {
            return
        }
        let selection = selectedTextRange
        let maxCharIndex = prospectiveText.index(prospectiveText.startIndex, offsetBy: MaxLength)
        text = prospectiveText.substring(to: maxCharIndex)
        selectedTextRange = selection
    }
}
