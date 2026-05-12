//
//  BrandSectionCell.swift
//  end
//
//  Created by Udit Singh Bisht on 17/03/26.
//

import UIKit

class BrandSectionCell: UICollectionViewCell {

    @IBOutlet weak var textField: UITextField!

    @IBOutlet weak var titleLabel: UILabel!
    private weak var cardView: UIView?
    var onTextChanged: ((String) -> Void)?
    
       override func awakeFromNib() {
           super.awakeFromNib()
           backgroundColor = .clear
               contentView.backgroundColor = .clear
               setupTextField()

               // Apply card style
               if let cardView = contentView.subviews.first {
                   self.cardView = cardView
                   applyGlassCard(cardView, cornerRadius: 20)
               }
       }
    
       override func prepareForReuse() {
           super.prepareForReuse()
           onTextChanged = nil
       }

       override func layoutSubviews() {
           super.layoutSubviews()
           if let cardView {
               applyGlassCard(cardView, cornerRadius: 20)
           }
       }
    
       func configure(title: String, placeholder: String, text: String) {
           titleLabel.text = title.uppercased()
           titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
           titleLabel.textColor = UIColor.white.withAlphaComponent(0.92)
           textField.placeholder = placeholder
           textField.text = text
       }
    
       private func setupTextField() {
           textField.textColor = .white
           textField.font = .systemFont(ofSize: 14, weight: .medium)
           textField.backgroundColor = UIColor(white: 0.15, alpha: 1)
           textField.layer.cornerRadius = 12
           textField.clipsToBounds = true
    
           let padding = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
           textField.leftView = padding
           textField.leftViewMode = .always
    
           textField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
       }
    
       @objc private func textChanged() {
           onTextChanged?(textField.text ?? "")
       }
   }
    
