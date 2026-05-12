//
//  CurrentTrendsContainerCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 11/02/26.
//

import UIKit

final class CurrentTrendsContainerCell: UICollectionViewCell {

    static let reuseIdentifier = "CurrentTrendsContainerCell"

    private let trendsCollectionView: UICollectionView

    // MARK: - Data (temporary)
    private let trends: [(image: String, title: String, isTrending: Bool)] = [
        ("trend0", "Y2K Glam", true),
        ("trend1", "Soft Girl", true),
        ("trend2", "Street Core", false),
        ("trend3", "Minimal Chic", false),
        ("trend4", "Vintage Fit", true)
    ]

    override init(frame: CGRect) {

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 16

        trendsCollectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )

        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.backgroundColor = .clear

        trendsCollectionView.backgroundColor = .clear
        trendsCollectionView.showsHorizontalScrollIndicator = false
        trendsCollectionView.dataSource = self
        trendsCollectionView.delegate = self

        trendsCollectionView.register(
            UINib(nibName: "TrendCardCell", bundle: nil),
            forCellWithReuseIdentifier: "TrendCardCell"
        )

        contentView.addSubview(trendsCollectionView)
        trendsCollectionView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            trendsCollectionView.topAnchor.constraint(equalTo: contentView.topAnchor),
            trendsCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            trendsCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            trendsCollectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }


    }

extension CurrentTrendsContainerCell: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return trends.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "TrendCardCell",
            for: indexPath
        ) as! TrendCardCell

        let trend = trends[indexPath.item]

        

        cell.configure(
            image: nil,
            title: trend.title,
            isTrending: trend.isTrending
        )
        return cell
    }
}

extension CurrentTrendsContainerCell: UICollectionViewDelegateFlowLayout {

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        return CGSize(width: 180, height: 240)
    }
}
