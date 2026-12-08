//
//  Hoarder.swift
//  StickerSlack
//
//  Created by neon443 on 10/03/2026.
//

import Foundation
import SwiftUI
import Combine
import UniformTypeIdentifiers
import Haptics

protocol Hoarder: ObservableObject {
	static var library: URL { get }
	var downloadedStickers: Set<String> { get set }
	var encoder: JSONEncoder { get }
	var decoder: JSONDecoder { get }
	
	nonisolated func download(emoji: any StickerProtocol, skipStoreIndex: Bool) async
	nonisolated func delete(emoji: any StickerProtocol, skipStoreIndex: Bool) async
}

class BaseHoarder: Hoarder {
	static let library: URL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SharedStorage.resolveAppGroupID()!)!.appendingPathComponent("Library", conformingTo: .directory)
	
	@Published var downloadedStickers: Set<String> = []

	var encoder: JSONEncoder = JSONEncoder()
	var decoder: JSONDecoder = JSONDecoder()

	nonisolated func download(emoji: any StickerProtocol, skipStoreIndex: Bool) async {
		try? await emoji.downloadImage()
		if !skipStoreIndex {
			await MainActor.run {
				Haptic.success.trigger()
			}
		}
	}
	
	nonisolated func delete(emoji: any StickerProtocol, skipStoreIndex: Bool) async {
		await emoji.deleteImage()
	}
	
	nonisolated func buildDownloadedStickers(for stickerType: String) async {
		var newSet: Set<String> = []
		let url = BaseHoarder.library.appendingPathComponent(stickerType, conformingTo: .directory)
		
		if let files = try? FileManager.default.contentsOfDirectory(atPath: url.safePath) {
			for file in files {
				let name = String(file.split(separator: ".")[0])
				newSet.insert(name)
			}
		}
		newSet.remove("DS_Store")
		let immutable = newSet
		await MainActor.run {
			self.downloadedStickers = []
			self.downloadedStickers = immutable
		}
		return
	}
	
	init() {}
}

struct SharedStorage {
	static func resolveAppGroupID() -> String? {
		guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
			  let data = try? Data(contentsOf: url),
			  let start = data.range(of: Data("<?xml".utf8)),
			  let end = data.range(of: Data("</plist>".utf8)) else { return "group..8626DL2GW3" }
		
		let plistData = data[start.lowerBound..<end.upperBound]
		guard let plist = try? PropertyListSerialization.propertyList(from: plistData, format: nil) as? [String: Any],
			  let ents = plist["Entitlements"] as? [String: Any],
			  let groups = ents["com.apple.security.application-groups"] as? [String]
		else { return "group..8626DL2GW3" }
		
		return groups.first
	}
	
	let groupID = resolveAppGroupID()
	let container = groupID.flatMap {
		FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0)
	}
	
	static let groupID = {
		Bundle.main.object(
			forInfoDictionaryKey: "APP_GROUP_ID"
		) as? String
	}()
	
	static var defaults: UserDefaults? {
		guard let groupID else { return nil }
		return UserDefaults(suiteName: groupID)
	}
}
