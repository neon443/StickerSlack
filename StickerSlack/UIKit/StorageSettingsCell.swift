//
//  StorageSettingsCell.swift
//  StickerSlack
//
//  Created by neon443 on 02/12/2026.
//

import Foundation
import UIKit

class StorageSettingsCell: UIStackView {
	var hoarder: EmojiHoarder
	
	var usedBar: UIView = .init()
	var otherBar: UIView = .init()
	var totalBar: UIView = .init()
	
	var usedConstraint: NSLayoutConstraint!
	var otherConstraint: NSLayoutConstraint!
	
	var usageLabel: UILabel!
	var labelStack: UIStackView!
	
	var otherStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	var totalStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	
	init(hoarder: EmojiHoarder) {
		self.hoarder = hoarder
		
		self.labelStack = UIStackView()
		self.usageLabel = UILabel()
		
		super.init(frame: .zero)
		
		setup()
		refreshUI()
	}
	
	required init(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	func setup() {
		self.axis = .vertical
		self.addArrangedSubview(labelStack)
		self.addArrangedSubview(totalBar)
		
		labelStack.axis = .horizontal
		let titleLabel = UILabel()
		titleLabel.text = "Storage"
		labelStack.addArrangedSubview(titleLabel)
		usageLabel.textColor = .gray
		labelStack.addArrangedSubview(usageLabel)
		
		totalBar.addSubview(otherBar)
		totalBar.addSubview(usedBar)
		usedBar.backgroundColor = .systemRed
		otherBar.backgroundColor = .systemGray
		totalBar.backgroundColor = .black
		totalBar.layer.cornerRadius = 3
		totalBar.clipsToBounds = true
		
		otherBar.translatesAutoresizingMaskIntoConstraints = false
		usedBar.translatesAutoresizingMaskIntoConstraints = false
		NSLayoutConstraint.activate([
			otherBar.leadingAnchor.constraint(equalTo: totalBar.leadingAnchor),
			otherBar.centerYAnchor.constraint(equalTo: totalBar.centerYAnchor),
			otherBar.heightAnchor.constraint(equalTo: totalBar.heightAnchor),
			
			usedBar.leadingAnchor.constraint(equalTo: totalBar.leadingAnchor),
			usedBar.centerYAnchor.constraint(equalTo: totalBar.centerYAnchor),
			usedBar.heightAnchor.constraint(equalTo: totalBar.heightAnchor),
			
			totalBar.heightAnchor.constraint(equalToConstant: 18)
		])
		
		usedConstraint = usedBar.widthAnchor.constraint(equalToConstant: 100)
		usedConstraint.isActive = true
		otherConstraint = otherBar.widthAnchor.constraint(equalToConstant: 200)
		otherConstraint.isActive = true
	}
	
	func refreshUI() {
		usedConstraint.isActive = false
		otherConstraint.isActive = false
		
		calculateStorages()
		usedConstraint = usedBar.widthAnchor.constraint(equalTo: totalBar.widthAnchor, multiplier: hoarder.usedStorage/totalStorage.value)
		otherConstraint = otherBar.widthAnchor.constraint(equalTo: totalBar.widthAnchor, multiplier: otherStorage.value/totalStorage.value)
		
		usedConstraint.isActive = true
		otherConstraint.isActive = true
		
		let used = Measurement(value: hoarder.usedStorage, unit: UnitInformationStorage.bytes)
		usageLabel.text = "\(Int(used.converted(to: .megabytes).value))"
	}
	
	func calculateStorages() {
		var storage: AnyObject?
		try? (EmojiHoarder.localTrieDict as NSURL).getResourceValue(&storage, forKey: URLResourceKey.volumeTotalCapacityKey)
		totalStorage = Measurement(value: storage as? Double ?? 0, unit: UnitInformationStorage.bytes)
		print(totalStorage)
		
		var availStorage: AnyObject?
		try? (EmojiHoarder.localTrieDict as NSURL).getResourceValue(&availStorage, forKey: URLResourceKey.volumeAvailableCapacityKey)
		otherStorage = Measurement(value: totalStorage.value-(availStorage as? Double ?? 0), unit: UnitInformationStorage.bytes)

	}
}
