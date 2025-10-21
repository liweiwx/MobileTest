//
//  ViewController.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/17.
//

import UIKit

class ViewController: UIViewController {
    // UI
    private let tableView = UITableView()
    private let refreshControl = UIRefreshControl()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    // Data
    private var bookingData: MTBookingResponse?
    private let dataManager = MTBookingDataManager.shared

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadBookingData()
        
        view.backgroundColor = .white
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 每次页面出现时都调用数据接口
        loadBookingData()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        title = "Booking 列表"
        view.backgroundColor = .systemBackground
        
        setupTableView()
        setupRefreshControl()
        setupLoadingIndicator()
        setupNavigationBar()
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(BookingTableViewCell.self, forCellReuseIdentifier: "BookingCell")
        tableView.register(UITableViewHeaderFooterView.self, forHeaderFooterViewReuseIdentifier: "header")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    private func setupLoadingIndicator() {
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupNavigationBar() {
        let refreshButton = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshData)
        )
        navigationItem.rightBarButtonItem = refreshButton
    }
    
    // MARK: - Data Loading
    
    private func loadBookingData() {
        print("页面出现，开始加载Booking数据")
        
        loadingIndicator.startAnimating()
        
        dataManager.getBookingData { [weak self] result in
            DispatchQueue.main.async {
                self?.loadingIndicator.stopAnimating()
                self?.refreshControl.endRefreshing()
                
                switch result {
                case .success(let data):
                    print("Booking数据加载成功:")
                    self?.printBookingData(data)
                    self?.bookingData = data
                    self?.tableView.reloadData()
                    
                case .failure(let error):
                    print("Booking数据加载失败: \(error.localizedDescription)")
                    self?.showErrorAlert(error)
                }
            }
        }
    }
    
    @objc private func refreshData() {
        print("用户触发刷新")
        loadBookingData()
    }
    
    // MARK: - Console Printing
    
    private func printBookingData(_ data: MTBookingResponse) {
        print("""
        Booking数据详情:
        - 运输参考号: \(data.shipReference)
        - 运输令牌: \(data.shipToken)
        - 值机核验: \(data.canIssueTicketChecking ? "可直接刷证核验": "无法核验")
        - 过期时间: \(data.expiryTime)
        - 持续时间: \(data.duration)秒
        - 运输段数量: \(data.segments.count)
        """)
        
        for (index, segment) in data.segments.enumerated() {
            print("""
            运输段 \(index + 1):
            - ID: \(segment.id)
            - 出发地: \(segment.originAndDestinationPair.origin.displayName) (\(segment.originAndDestinationPair.originCity))
            - 目的地: \(segment.originAndDestinationPair.destination.displayName) (\(segment.originAndDestinationPair.destinationCity))
            """)
        }
    }
    
    // MARK: - Error Handling
    
    private func showErrorAlert(_ error: DataManagerError) {
        let alert = UIAlertController(
            title: "错误",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return bookingData?.segments.count ?? 0
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        var header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "header")
        if header == nil {
            header = UITableViewHeaderFooterView(reuseIdentifier: "header")
        }
        header?.frame = CGRect(x: 0, y: 0, width: view.frame.size.width, height: 200)
        if header?.viewWithTag(100000) == nil, let header = header {
            let detailInfoLabel = UILabel()
            header.addSubview(detailInfoLabel)
            detailInfoLabel.tag = 100000
            detailInfoLabel.numberOfLines = 0
            detailInfoLabel.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                detailInfoLabel.topAnchor.constraint(equalTo: header.topAnchor),
                detailInfoLabel.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 20),
                detailInfoLabel.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -20),
                detailInfoLabel.bottomAnchor.constraint(equalTo: header.bottomAnchor)
            ])
            
        }
        if let label = header?.viewWithTag(100000) as? UILabel,
           let data = bookingData {
            label.text = """
        Booking数据详情:
        - 运输参考号: \(data.shipReference)
        - 运输令牌: \(data.shipToken)
        - 值机核验: \(data.canIssueTicketChecking ? "可直接刷证核验": "无法核验")
        - 过期时间: \(Date(timeIntervalSince1970: Double(data.expiryTime) ?? 0).formateDate())
        - 持续时间: \(data.duration)秒
        - 运输段数量: \(data.segments.count)
        """
        }
        
        return header
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 200
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BookingCell", for: indexPath) as! BookingTableViewCell
        
        if let segment = bookingData?.segments[indexPath.row] {
            cell.configure(with: segment)
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if let segment = bookingData?.segments[indexPath.row] {
            print("用户点击了运输段: \(segment.id)")
        }
    }
}

