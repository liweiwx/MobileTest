//
//  MTBookingService.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/17.
//

import Foundation

// MARK: - Booking Service Protocol
protocol MTBookingServiceProtocol {
    func fetchBookingData(completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void)
}

// MARK: - Booking Service Implementation
class MTBookingService: MTBookingServiceProtocol {

    private let mockDataFileName = "booking"
    
    func fetchBookingData(completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void) {
        // 模拟网络延迟
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 1.0) {
            self.loadMockData(completion: completion)
        }
    }
    
    private func loadMockData(completion: @escaping (MTDataManagerResult<MTBookingResponse>) -> Void) {
        guard let path = Bundle.main.path(forResource: mockDataFileName, ofType: "json") else {
            completion(.failure(.invalidData))
            return
        }
        
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            let bookingResponse = try JSONDecoder().decode(MTBookingResponse.self, from: data)

            // 模拟网络请求成功
            DispatchQueue.main.async {
                completion(.success(bookingResponse))
            }
        } catch {
            DispatchQueue.main.async {
                completion(.failure(.networkError(error.localizedDescription)))
            }
        }
    }
}
