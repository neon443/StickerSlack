//
//  WhatsAppExportView.swift
//  StickerSlack
//
//  Created by neon443 on 10/12/2026.
//

import Foundation
import UIKit

class WhatsAppExportView: UIViewController {
	var hoarder: EmojiHoarder
	var pack: EmojiPack
	
	init(hoarder: EmojiHoarder, pack: EmojiPack) {
		self.hoarder = hoarder
		self.pack = pack
		super.init(nibName: nil, bundle: nil)
	}
	
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	func setup() {
		
	}
	
	func refreshUI() {
		
	}
}
