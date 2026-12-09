//
//  SharedStorage.swift
//  StickerSlack
//
//  Created by neon443 on 08/12/2026.
//

import Foundation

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
	
	static let groupID = resolveAppGroupID()
	static let container = groupID.flatMap {
		FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0)
	}
	
	static var defaults: UserDefaults? {
		guard let groupID else { return nil }
		return UserDefaults(suiteName: groupID)
	}
}
