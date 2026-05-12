//
//  AddDetailsImageCell.swift
//  end
//
//  Created by geu on 19/02/26.
//

import UIKit

class AddDetailsImageCell: UICollectionViewCell {
    
    @IBOutlet weak var previewImageView: UIImageView!
    private let nameTextField = UITextField()
    var onNameChanged: ((String) -> Void)?
        
        override func awakeFromNib() {
            super.awakeFromNib()
            
            previewImageView.layer.cornerRadius = 20
            previewImageView.clipsToBounds = true
            previewImageView.contentMode = .scaleAspectFit
            previewImageView.isUserInteractionEnabled = true
            previewImageView.backgroundColor = .clear
          
            
            setupTextField()
        }
        
        override func prepareForReuse() {
            super.prepareForReuse()
            onNameChanged = nil
        }

        func configure(image: UIImage?, itemName: String) {
            previewImageView.image = image
            nameTextField.text = itemName
        }

        private func setupTextField() {
            
            nameTextField.placeholder = "Name your item (e.g., Vintage Denim Jacket)"
            nameTextField.backgroundColor = UIColor.black.withAlphaComponent(0.6)
            nameTextField.textColor = .white
            nameTextField.layer.cornerRadius = 12
            nameTextField.translatesAutoresizingMaskIntoConstraints = false
            nameTextField.returnKeyType = .done
            
            nameTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 40))
            nameTextField.leftViewMode = .always
            nameTextField.addTarget(self, action: #selector(nameChanged), for: .editingChanged)
            
            previewImageView.addSubview(nameTextField)
            
            NSLayoutConstraint.activate([
                nameTextField.leadingAnchor.constraint(equalTo: previewImageView.leadingAnchor, constant: 16),
                nameTextField.trailingAnchor.constraint(equalTo: previewImageView.trailingAnchor, constant: -16),
                nameTextField.bottomAnchor.constraint(equalTo: previewImageView.bottomAnchor, constant: -16),
                nameTextField.heightAnchor.constraint(equalToConstant: 44)
            ])
        }

        @objc private func nameChanged() {
            onNameChanged?(nameTextField.text ?? "")
        }
    }
