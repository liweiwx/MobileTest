//
//  Date+ext.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/20.
//

import Foundation
// MARK: 日期格式
extension Date {
    func formateDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY-MM-dd HH:mm:ss"
        
        return formatter.string(from: self)
    }
}
