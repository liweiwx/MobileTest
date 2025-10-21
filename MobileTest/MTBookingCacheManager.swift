//
//  MTBookingCacheManager.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/17.
//

import Foundation

// MARK: - Cache Manager Protocol
protocol MTBookingCacheManagerProtocol {
    func saveBookingData(_ data: MTBookingResponse)
    func loadBookingData() -> MTCachedBookingData?
    func clearCache()
    func isCacheValid() -> Bool
}

// MARK: - Cache Manager Implementation
class MTBookingCacheManager: MTBookingCacheManagerProtocol {

    private let cacheKey = "cached_booking_data"
    private let userDefaults = UserDefaults.standard
    
    func saveBookingData(_ data: MTBookingResponse) {
        let currentTime = Date().timeIntervalSince1970
        let expiryTime = currentTime + Double(data.duration)
        
        let cachedData = MTCachedBookingData(
            data: data,
            timestamp: currentTime,
            expiryTime: expiryTime
        )
        
        do {
            let encodedData = try JSONEncoder().encode(cachedData)
            userDefaults.set(encodedData, forKey: cacheKey)
            print("缓存数据已保存 - 过期时间: \(Date(timeIntervalSince1970: expiryTime))")
        } catch {
            print("缓存保存失败: \(error.localizedDescription)")
        }
    }
    
    func loadBookingData() -> MTCachedBookingData? {
        guard let data = userDefaults.data(forKey: cacheKey) else {
            print("未找到缓存数据")
            return nil
        }
        
        do {
            let cachedData = try JSONDecoder().decode(MTCachedBookingData.self, from: data)
            print("缓存数据加载成功 - 时间戳: \(Date(timeIntervalSince1970: cachedData.timestamp))")
            return cachedData
        } catch {
            print("缓存数据解析失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    func clearCache() {
        userDefaults.removeObject(forKey: cacheKey)
        print("缓存已清除")
    }
    
    func isCacheValid() -> Bool {
        guard let cachedData = loadBookingData() else {
            return false
        }
        
        let isValid = !cachedData.isExpired
        print("缓存有效性检查: \(isValid ? "有效" : "无效")")
        return isValid
    }
}
