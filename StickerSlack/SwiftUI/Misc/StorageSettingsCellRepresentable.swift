//
//  StorageSettingsCell.swift
//  StickerSlack
//
//  Created by neon443 on 02/12/2026.
//

import Foundation
import SwiftUI

struct StorageSettingsCellRepresentable: UIViewRepresentable {
	var hoarder: EmojiHoarder
	
	func makeUIView(context: Context) -> StorageSettingsCell {
		let view = StorageSettingsCell(hoarder: hoarder)
		return view
	}
	
	func updateUIView(_ uiView: StorageSettingsCell, context: Context) {
		uiView.refreshUI()
	}
	
	@available(iOS 16, *)
	func sizeThatFits(_ proposal: ProposedViewSize, uiView: StorageSettingsCell, context: Context) -> CGSize? {
		let targetWidth = proposal.width ?? UIScreen.main.bounds.width
		let size = uiView.systemLayoutSizeFitting(
			CGSize(width: targetWidth, height: UIView.layoutFittingCompressedSize.height),
			withHorizontalFittingPriority: .required,
			verticalFittingPriority: .fittingSizeLevel
		)
		return CGSize(width: targetWidth, height: size.height)
	}
}
