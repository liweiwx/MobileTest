//
//  MTBookingModels.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/17.
//

import Foundation

// MARK: - Booking Response Model
struct MTBookingResponse: Codable {
    let shipReference: String
    let shipToken: String
    let canIssueTicketChecking: Bool
    let expiryTime: String
    let duration: Int
    let segments: [MTSegment]
}

// MARK: - Segment Model
struct MTSegment: Codable {
    let id: Int
    let originAndDestinationPair: MTOriginAndDestinationPair
}

// MARK: - Origin and Destination Pair Model
struct MTOriginAndDestinationPair: Codable {
    let destination: MTLocation
    let destinationCity: String
    let origin: MTLocation
    let originCity: String
}

// MARK: - Location Model
struct MTLocation: Codable {
    let code: String
    let displayName: String
    let url: String
}

// MARK: - Cached Booking Data
struct MTCachedBookingData: Codable {
    let data: MTBookingResponse
    let timestamp: TimeInterval
    let expiryTime: TimeInterval
    
    var isExpired: Bool {
        return Date().timeIntervalSince1970 > expiryTime
    }
}

// MARK: - Data Manager Result
enum MTDataManagerResult<T> {
    case success(T)
    case failure(DataManagerError)
}

// MARK: - Data Manager Error
enum DataManagerError: Error, LocalizedError {
    case networkError(String)
    case cacheError(String)
    case dataExpired
    case invalidData
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "网络错误: \(message)"
        case .cacheError(let message):
            return "缓存错误: \(message)"
        case .dataExpired:
            return "数据已过期"
        case .invalidData:
            return "无效数据"
        case .unknown(let message):
            return "未知错误: \(message)"
        }
    }
}
