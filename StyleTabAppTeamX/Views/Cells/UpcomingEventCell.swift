//
//  UpcomingEventCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 07/04/26.
//
import UIKit

final class UpcomingEventCell: UICollectionViewCell {
    // MARK: - IBOutlets
    static let reuseIdentifier = "UpcomingEventCell"
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var eventImageView: UIImageView!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!   // date + time combined
    @IBOutlet weak var statusLabel: UILabel!
    private let gradientLayer = CAGradientLayer()
    private let borderLayer = CAShapeLayer()
    private let emptyTitleLabel = UILabel()
    private let emptySubtitleLabel = UILabel()
    private let emptyStack = UIStackView()
    
    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
        gradientLayer.cornerRadius = containerView.layer.cornerRadius
        borderLayer.path = UIBezierPath(
            roundedRect: containerView.bounds.insetBy(dx: 0.6, dy: 0.6),
            cornerRadius: containerView.layer.cornerRadius
        ).cgPath
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        
        contentView.backgroundColor = .clear
        
        containerView.backgroundColor = UIColor(red: 0.02, green: 0.02, blue: 0.07, alpha: 1)
        containerView.layer.cornerRadius = 20
        containerView.clipsToBounds = true
        gradientLayer.colors = [
            UIColor(red: 0.08, green: 0.06, blue: 0.20, alpha: 1).cgColor,
            UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        
        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.strokeColor = UIColor.white.withAlphaComponent(0.08).cgColor
        borderLayer.lineWidth = 1.2
        containerView.layer.addSublayer(borderLayer)
        
        eventImageView.layer.cornerRadius = 14
        eventImageView.clipsToBounds = true
        eventImageView.tintColor = UIColor(red: 0.76, green: 0.38, blue: 1, alpha: 1)
        eventImageView.backgroundColor = UIColor(red: 0.26, green: 0.13, blue: 0.52, alpha: 0.24)
        eventImageView.contentMode = .scaleAspectFill
        
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.62)
        subtitleLabel.font = .systemFont(ofSize: 15, weight: .medium)
        
        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.textAlignment = .center
        statusLabel.layer.cornerRadius = 10
        statusLabel.clipsToBounds = true
        statusLabel.setContentHuggingPriority(.required, for: .horizontal)
        statusLabel.isHidden = true
        
        emptyTitleLabel.text = "No event yet"
        emptyTitleLabel.textColor = UIColor(red: 0.91, green: 0.29, blue: 1, alpha: 1)
        emptyTitleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        emptyTitleLabel.textAlignment = .center
        
        emptySubtitleLabel.text = "Plan your outfit"
        emptySubtitleLabel.textColor = UIColor.white.withAlphaComponent(0.62)
        emptySubtitleLabel.font = .systemFont(ofSize: 15, weight: .medium)
        emptySubtitleLabel.textAlignment = .center
        
        emptyStack.axis = .vertical
        emptyStack.alignment = .leading
        emptyStack.spacing = 8
        emptyStack.isHidden = true
        emptyStack.addArrangedSubview(emptyTitleLabel)
        emptyStack.addArrangedSubview(emptySubtitleLabel)
        
        containerView.addSubview(emptyStack)
        emptyStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            emptyStack.leadingAnchor.constraint(equalTo: eventImageView.trailingAnchor, constant: 18),
            emptyStack.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -20),
            emptyStack.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }
    
    // MARK: - Empty State
    func configureEmptyState() {
        titleLabel.isHidden = true
        subtitleLabel.isHidden = true
        statusLabel.isHidden = true
        eventImageView.isHidden = false
        eventImageView.image = UIImage(named: "style_event_calendar")
        eventImageView.tintColor = nil
        eventImageView.backgroundColor = .clear
        emptyStack.isHidden = false
    }
    
    // MARK: - Configure Event
    func configure(event: EventModel) {
        
        statusLabel.isHidden = true
        titleLabel.isHidden = false
        subtitleLabel.isHidden = false
        eventImageView.isHidden = false
        emptyStack.isHidden = true
        
        titleLabel.text = event.title
        subtitleLabel.text = "\(event.date) • \(event.time)"
        
        // 🔥 IMAGE HANDLING FIX
        if let image = event.image {
            eventImageView.image = image
            eventImageView.contentMode = .scaleAspectFit
            eventImageView.backgroundColor = .white
            eventImageView.tintColor = nil
        } else {
            // fallback if image missing
            eventImageView.image = UIImage(systemName: "sparkles")
            eventImageView.contentMode = .center
            eventImageView.tintColor = UIColor(red: 0.76, green: 0.38, blue: 1, alpha: 1)
            eventImageView.backgroundColor = UIColor(red: 0.26, green: 0.13, blue: 0.52, alpha: 0.24)
        }
    }
}
