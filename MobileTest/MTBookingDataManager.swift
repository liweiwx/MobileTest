//
//  MTBookingDataManager.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/17.
//

import Foundation

// MARK: - Data Manager Protocol
protocol MTBookingDataManagerProtocol {
    func getBookingData(forceRefresh: Bool, completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void)
    func refreshBookingData(completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void)
}

// MARK: - Data Manager Implementation
class MTBookingDataManager: MTBookingDataManagerProtocol {

    static let shared = MTBookingDataManager()

    private let service: MTBookingServiceProtocol
    private let cacheManager: MTBookingCacheManagerProtocol

    private init(service: MTBookingServiceProtocol = MTBookingService(),
                 cacheManager: MTBookingCacheManagerProtocol = MTBookingCacheManager()) {
        self.service = service
        self.cacheManager = cacheManager
    }
    
    // MARK: - Public Methods
    
    func getBookingData(forceRefresh: Bool = false, completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void) {
        print("开始获取Booking数据 - 强制刷新: \(forceRefresh)")
        
        // 如果不强制刷新，先检查缓存
        if !forceRefresh {
            if let cachedData = cacheManager.loadBookingData(), cacheManager.isCacheValid() {
                print("使用缓存数据")
                completion(.success(cachedData.data))
                return
            }
        }
        
        // 获取新数据
        fetchFreshData(completion: completion)
    }
    
    func refreshBookingData(completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void) {
        print("强制刷新Booking数据")
        getBookingData(forceRefresh: true, completion: completion)
    }
    
    // MARK: - Private Methods
    
    private func fetchFreshData(completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void) {
        print("从服务层获取新数据")
        
        service.fetchBookingData { [weak self] result in
            switch result {
            case .success(let bookingData):
                print("服务层数据获取成功")
                
                // 保存到缓存
                self?.cacheManager.saveBookingData(bookingData)
                
                // 返回数据
                completion(.success(bookingData))
                
            case .failure(let error):
                print("服务层数据获取失败: \(error.localizedDescription)")
                
                // 如果服务层失败，尝试使用缓存数据
                if let cachedData = self?.cacheManager.loadBookingData() {
                    print("服务层失败，使用缓存数据")
                    completion(.success(cachedData.data))
                } else {
                    print("无可用缓存数据")
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Utility Methods
    
    func getCachedDataIfAvailable() -> MTBookingResponse? {
        guard let cachedData = cacheManager.loadBookingData() else {
            return nil
        }
        return cachedData.data
    }
    
    func clearAllData() {
        cacheManager.clearCache()
        print("所有数据已清除")
    }
}
