//
//  RecentlyDeletedContainerCell.swift
//  end
//
//  Created by Udit Singh Bisht on 14/02/26.
//

import UIKit

class RecentlyDeletedContainerCell: UICollectionViewCell {
    
    @IBOutlet weak var collectionheight: NSLayoutConstraint!
    @IBOutlet weak var CardView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var totalPriceLabel: UILabel!

    var deletedItems: [ClothingItem] = []
    private var didDetachFixedXibLayout = false

       override func awakeFromNib() {
           super.awakeFromNib()

           // CARD STYLE
           contentView.backgroundColor = .clear
           backgroundColor = .clear
           clipsToBounds = false
           contentView.clipsToBounds = false


           applyStatsGradientCard(CardView, cornerRadius: 20)
          

           // COLLECTION VIEW SETUP
           collectionView.dataSource = self
           collectionView.delegate = self
           collectionView.backgroundColor = .clear

           if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
               layout.minimumLineSpacing = 6
               layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
           }
           
           // REGISTER ITEM CELL
           let nib = UINib(nibName: "RecentlyDeletedCell", bundle: nil)
           collectionView.register(nib, forCellWithReuseIdentifier: "RecentlyDeletedCell")

           // LOAD DATA
           loadDeletedItems()
       }

    override func layoutSubviews() {
        super.layoutSubviews()
        detachFixedXibLayoutIfNeeded()
        CardView.frame = contentView.bounds
        applyStatsGradientCard(CardView, cornerRadius: 20)
    }

    private func detachFixedXibLayoutIfNeeded() {
        guard !didDetachFixedXibLayout else { return }
        didDetachFixedXibLayout = true
        CardView.removeFromSuperview()
        CardView.translatesAutoresizingMaskIntoConstraints = true
        contentView.addSubview(CardView)
    }
    func updateCollectionHeight() {
        let rowHeight: CGFloat = 60
        let spacing: CGFloat = 12
        let maxVisibleRows: CGFloat = 4

        let rows = CGFloat(deletedItems.count)

        // ✅ If empty show zero height
        guard rows > 0 else {
            collectionheight.constant = 0
            collectionView.isScrollEnabled = false
            return
        }

        if rows <= maxVisibleRows {
            // ✅ Grow dynamically with content
            let height = (rows * rowHeight) + ((rows - 1) * spacing)
            collectionheight.constant = height
            collectionView.isScrollEnabled = false
        } else {
            // ✅ Cap at 4 rows then scroll
            let height = (maxVisibleRows * rowHeight) + ((maxVisibleRows - 1) * spacing)
            collectionheight.constant = height
            collectionView.isScrollEnabled = true
        }
    }
    func loadDeletedItems() {
        deletedItems = WardrobeStore.shared.recentlyDeleted
        collectionView.reloadData()
        updateTotal()
        updateCollectionHeight()
    }

    func updateTotal() {
        totalPriceLabel.isHidden = true
    }
   }

   extension RecentlyDeletedContainerCell: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

       func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
           return deletedItems.count
       }

       func collectionView(_ collectionView: UICollectionView,
                           cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

           let cell = collectionView.dequeueReusableCell(
               withReuseIdentifier: "RecentlyDeletedCell",
               for: indexPath
           ) as! RecentlyDeletedCell

           let item = deletedItems[indexPath.item]
           cell.configure(item: item)

           cell.onRestore = { [weak self] in
               self?.loadDeletedItems()
           }

           return cell
       }

       func collectionView(_ collectionView: UICollectionView,
                           layout collectionViewLayout: UICollectionViewLayout,
                           sizeForItemAt indexPath: IndexPath) -> CGSize {

           return CGSize(width: collectionView.frame.width - 32, height: 60)
       }
   }
