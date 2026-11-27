//
//  StorageCellView.swift
//  StickerSlack
//
//  Created by neon443 on 26/11/2026.
//

import Foundation
import SwiftUI

struct StorageCellView: View {
	@State var totalStorage: Int = 0
	@State var usedStorage: CGFloat = 0
	@State var stickerSlackStorage: CGFloat = 0
	
    var body: some View {
		VStack {
			HStack {
				Text("")
				Spacer()
				Text("\(totalStorage)")
					.onAppear {
						var totalStorage: AnyObject?
						try? (EmojiHoarder.localTrieDict as NSURL).getResourceValue(&totalStorage, forKey: URLResourceKey.volumeTotalCapacityKey)
					}
			}
			HStack(spacing: 0) {
				Rectangle()
			}
			.clipShape(RoundedRectangle(cornerRadius: 5))
		}
    }
}

#Preview {
	StorageCellView()
}
