//
//  UIImage.swift
//  StickerSlack
//
//  Created by neon443 on 04/12/2026.
//

import Foundation
import UIKit

extension UIImage {
	func resize(to targetSize: CGSize) -> UIImage {
		let renderer = UIGraphicsImageRenderer(size: targetSize)
		let resizedImage = renderer.image { _ in
			self.draw(in: CGRect(origin: .zero, size: targetSize))
		}
		return resizedImage
	}
}
