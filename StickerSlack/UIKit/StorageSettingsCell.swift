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
	var totalStorageLabel: UILabel!
	var labelStack: UIStackView!
	
	var otherStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	var totalStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	
	var keyStack: UIStackView!
	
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
		self.spacing = 8
		self.addArrangedSubview(labelStack)
		self.addArrangedSubview(totalBar)
		
		labelStack.axis = .horizontal
		let titleLabel = UILabel()
		titleLabel.text = "Storage"
		labelStack.addArrangedSubview(titleLabel)
		
		let trailingStack = UIStackView()
		labelStack.addArrangedSubview(trailingStack)
		
		usageLabel.textColor = .gray
		usageLabel.font = .preferredFont(forTextStyle: .subheadline)
		trailingStack.addArrangedSubview(usageLabel)
		
		let usedUnitLabel = UILabel()
		usedUnitLabel.text = " MB of "
		usedUnitLabel.textColor = .gray
		usedUnitLabel.font = .preferredFont(forTextStyle: .subheadline)
		trailingStack.addArrangedSubview(usedUnitLabel)
		
		totalStorageLabel = UILabel()
		totalStorageLabel.text = "69"
		totalStorageLabel.textColor = .gray
		totalStorageLabel.font = .preferredFont(forTextStyle: .subheadline)
		trailingStack.addArrangedSubview(totalStorageLabel)
		
		let totalUnitLabel = UILabel()
		totalUnitLabel.text = " GB used"
		totalUnitLabel.textColor = .gray
		totalUnitLabel.font = .preferredFont(forTextStyle: .subheadline)
		trailingStack.addArrangedSubview(totalUnitLabel)
		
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
		
		let redCircle = UIView()
		redCircle.layer.cornerRadius = 8
		redCircle.clipsToBounds = true
		redCircle.backgroundColor = .systemRed
		redCircle.translatesAutoresizingMaskIntoConstraints = false
		redCircle.heightAnchor.constraint(equalToConstant: 16).isActive = true
		redCircle.widthAnchor.constraint(equalToConstant: 16).isActive = true
		
		let ssLabel = UILabel()
		ssLabel.text = "StickerSlack Emojis"
		ssLabel.font = .preferredFont(forTextStyle: .caption1)
		
		let grayCircle = UIView()
		grayCircle.layer.cornerRadius = 8
		grayCircle.clipsToBounds = true
		grayCircle.backgroundColor = .systemGray
		grayCircle.translatesAutoresizingMaskIntoConstraints = false
		grayCircle.heightAnchor.constraint(equalToConstant: 16).isActive = true
		grayCircle.widthAnchor.constraint(equalToConstant: 16).isActive = true
		
		let otherLabel = UILabel()
		otherLabel.text = "Other Apps & Data"
		otherLabel.font = .preferredFont(forTextStyle: .caption1)
		
		keyStack = UIStackView(arrangedSubviews: [redCircle, ssLabel, grayCircle, otherLabel, UIView()])
		keyStack.heightAnchor.constraint(equalToConstant: 16).isActive = true
		keyStack.axis = .horizontal
		keyStack.spacing = 8
		self.addArrangedSubview(keyStack)
		
		NotificationCenter.default.addObserver(
			self,
			selector: #selector(notifRecieved),
			name: EmojiHoarder.NotifCategory.downloadedEmojis.name,
			object: nil
		)
	}
	
	func refreshUI() {
		usedConstraint.isActive = false
		otherConstraint.isActive = false
		
		calculateStorages()
		usedConstraint = usedBar.widthAnchor.constraint(equalTo: totalBar.widthAnchor, multiplier: min(1, hoarder.usedStorage/totalStorage.value))
		otherConstraint = otherBar.widthAnchor.constraint(equalTo: totalBar.widthAnchor, multiplier: min(1, otherStorage.value/totalStorage.value))
		
		usedConstraint.isActive = true
		otherConstraint.isActive = true
		
		let used = Measurement(value: hoarder.usedStorage, unit: UnitInformationStorage.bytes)
		usageLabel.text = "\(Int(used.converted(to: .megabytes).value))"
		
		totalStorageLabel.text = "\(Int(totalStorage.converted(to: .gigabytes).value.rounded()))"
	}
	
	override func didMoveToWindow() {
		refreshUI()
	}
	
	@objc func notifRecieved() {
		self.refreshUI()
	}
	
	func calculateStorages() {
		var storage: AnyObject?
		try? (EmojiHoarder.library as NSURL).getResourceValue(&storage, forKey: URLResourceKey.volumeTotalCapacityKey)
		totalStorage = Measurement(value: storage as? Double ?? 0, unit: UnitInformationStorage.bytes)
		print(totalStorage)
		
		var availStorage: AnyObject?
		try? (EmojiHoarder.localTrieDict as NSURL).getResourceValue(&availStorage, forKey: URLResourceKey.volumeAvailableCapacityKey)
		otherStorage = Measurement(value: totalStorage.value-(availStorage as? Double ?? 0), unit: UnitInformationStorage.bytes)
	}
}
