//
//  MTBookingTableViewCell.swift
//  MobileTest
//
//  Created by Vandy on 2025/10/17.
//

import UIKit

class BookingTableViewCell: UITableViewCell {
    
    // MARK: - UI Components
    private let containerView = UIView()
    private let segmentIdLabel = UILabel()
    private let originLabel = UILabel()
    private let destinationLabel = UILabel()
    private let arrowImageView = UIImageView()
    private let cityLabel = UILabel()
    
    // MARK: - Initialization
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        setupContainerView()
        setupLabels()
        setupArrowImage()
        setupConstraints()
    }
    
    private func setupContainerView() {
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 4
        containerView.layer.shadowOpacity = 0.1
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(containerView)
    }
    
    private func setupLabels() {
        // Segment ID Label
        segmentIdLabel.font = UIFont.boldSystemFont(ofSize: 16)
        segmentIdLabel.textColor = .systemBlue
        segmentIdLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Origin Label
        originLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        originLabel.textColor = .label
        originLabel.textAlignment = .center
        originLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Destination Label
        destinationLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        destinationLabel.textColor = .label
        destinationLabel.textAlignment = .center
        destinationLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // City Label
        cityLabel.font = UIFont.systemFont(ofSize: 14)
        cityLabel.textColor = .secondaryLabel
        cityLabel.textAlignment = .center
        cityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(segmentIdLabel)
        containerView.addSubview(originLabel)
        containerView.addSubview(destinationLabel)
        containerView.addSubview(cityLabel)
    }
    
    private func setupArrowImage() {
        arrowImageView.image = UIImage(systemName: "arrow.right")
        arrowImageView.tintColor = .systemBlue
        arrowImageView.contentMode = .scaleAspectFit
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(arrowImageView)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Container View
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            // Segment ID Label
            segmentIdLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            segmentIdLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            // Origin Label
            originLabel.topAnchor.constraint(equalTo: segmentIdLabel.bottomAnchor, constant: 8),
            originLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            originLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8),
            
            // Arrow Image
            arrowImageView.centerYAnchor.constraint(equalTo: originLabel.centerYAnchor),
            arrowImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 24),
            arrowImageView.heightAnchor.constraint(equalToConstant: 24),
            
            // Destination Label
            destinationLabel.topAnchor.constraint(equalTo: segmentIdLabel.bottomAnchor, constant: 8),
            destinationLabel.leadingAnchor.constraint(equalTo: arrowImageView.trailingAnchor, constant: 8),
            destinationLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // City Label
            cityLabel.topAnchor.constraint(equalTo: originLabel.bottomAnchor, constant: 4),
            cityLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            cityLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            cityLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
    }
    
    // MARK: - Configuration
    
    func configure(with segment: MTSegment) {
        segmentIdLabel.text = "运输段 #\(segment.id)"
        originLabel.text = segment.originAndDestinationPair.origin.displayName
        destinationLabel.text = segment.originAndDestinationPair.destination.displayName
        cityLabel.text = "\(segment.originAndDestinationPair.originCity) → \(segment.originAndDestinationPair.destinationCity)"
    }
}
