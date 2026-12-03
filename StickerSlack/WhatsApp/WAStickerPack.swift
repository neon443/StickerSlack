//
//  WAStickerPack.swift
//  StickerSlack
//
//  Created by neon443 on 03/12/2026.
//

import Foundation

struct WAStickerPack: Codable {
	var ios_app_store_link: String
	var android_play_store_link: String
	var identifier: String
	var name: String
	var publisher: String
	var tray_image: String
	var stickers: [WASticker]
	var animated_sticker_pack: Bool
}

struct WASticker: Codable {
	var image_data: String
//	var emojis: [String]
//	var accessibility_text: String
}

struct WALimits {
	static let MaxStaticStickerFileSize: Int = 100 * 1024
	static let MaxAnimatedStickerFileSize: Int = 500 * 1024
	static let MaxTrayImageFileSize: Int = 50 * 1024

	static let MinAnimatedStickerFrameDurationMS: Int = 8
	static let MaxAnimatedStickerTotalDurationMS: Int = 10000

	static let TrayImageDimensions: CGSize = CGSize(width: 96, height: 96)
	static let ImageDimensions: CGSize = CGSize(width: 512, height: 512)

	static let MinStickersPerPack: Int = 3
	static let MaxStickersPerPack: Int = 30

	static let MaxCharLimit128: Int = 128

	static let MaxEmojisCount: Int = 3

	static let MaxStaticStickerAccessibilityTextCharLimit = 125
	static let MaxAnimatedStickerAccessibilityTextCharLimit = 255
}
