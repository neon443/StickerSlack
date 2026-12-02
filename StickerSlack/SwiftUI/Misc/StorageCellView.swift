//
//  StorageCellView.swift
//  StickerSlack
//
//  Created by neon443 on 26/11/2026.
//

import Foundation
import SwiftUI

struct StorageCellView: View {
	@ObservedObject var hoarder: EmojiHoarder
	
	@State var totalStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	@State var usedStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	@State var stickerSlackStorage: Measurement<UnitInformationStorage> = .init(value: 1, unit: .exabytes)
	
    var body: some View {
		VStack {
			HStack {
				Text("Storage")
				Spacer()
				Text("\(Int(stickerSlackStorage.value.rounded(.up))) \(stickerSlackStorage.unit.symbol)")
					.foregroundStyle(.gray)
					.onAppear {
						stickerSlackStorage = Measurement(value: hoarder.usedStorage, unit: UnitInformationStorage.bytes).converted(to: .megabytes)
					}
				Text("of")
				Text("\(Int(totalStorage.value.rounded())) \(totalStorage.unit.symbol)")
					.foregroundStyle(.gray)
					.onAppear {
						var storage: AnyObject?
						try? (EmojiHoarder.localTrieDict as NSURL).getResourceValue(&storage, forKey: URLResourceKey.volumeTotalCapacityKey)
						let measurement = Measurement(value: storage as? Double ?? 0, unit: UnitInformationStorage.bytes)
						totalStorage = measurement.converted(to: UnitInformationStorage.gigabytes)
						print(totalStorage)
						
						var availStorage: AnyObject?
						try? (EmojiHoarder.localTrieDict as NSURL).getResourceValue(&availStorage, forKey: URLResourceKey.volumeAvailableCapacityKey)
						let unit = Measurement(value: availStorage as? Double ?? 0, unit: UnitInformationStorage.bytes)
						usedStorage = unit.converted(to: UnitInformationStorage.gigabytes)
						print(totalStorage - usedStorage)
					}
				Text("used")
			}
			.padding(.top, 8)
			HStack(spacing: 1) {
				Rectangle()
					.foregroundStyle(.red)
				Rectangle()
					.foregroundStyle(.gray)
				Rectangle()
					.foregroundStyle(.black)
			}
			.background(.black)
			.clipShape(RoundedRectangle(cornerRadius: 5))
			.frame(maxHeight: 30)
			HStack {
				HStack {
					Circle()
						.foregroundStyle(.red)
						.frame(maxHeight: 20)
					Text("StickerSlack")
				}
				HStack {
					Circle()
						.foregroundStyle(.gray)
						.frame(maxHeight: 16)
					Text("Other Apps")
				}
				Spacer()
			}
			.padding(.vertical, 8)
		}
    }
}

#Preview {
	StorageCellView(hoarder: EmojiHoarder())
}
