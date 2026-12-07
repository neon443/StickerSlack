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
	
	static func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
	   let size = image.size
	   
	   let widthRatio  = targetSize.width  / size.width
	   let heightRatio = targetSize.height / size.height
	   
	   // Figure out what our orientation is, and use that to form the rectangle
	   var newSize: CGSize
	   if(widthRatio > heightRatio) {
		   newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
	   } else {
		   newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
	   }
	   
	   // This is the rect that we've calculated out and this is what is actually used below
	   let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
	   
	   // Actually do the resizing to the rect using the ImageContext stuff
	   UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
	   image.draw(in: rect)
	   let newImage = UIGraphicsGetImageFromCurrentImageContext()
	   UIGraphicsEndImageContext()
	   
	   return newImage!
   }

}

extension CGImage {
	func resize(to targetSize: CGSize) -> CGImage {
		let width = Int(targetSize.width)
		let height = Int(targetSize.height)
		guard let context = CGContext(
			data: nil,
			width: width,
			height: height,
			bitsPerComponent: self.bitsPerComponent,
			bytesPerRow: self.bytesPerRow,
			space: self.colorSpace ?? CGColorSpaceCreateDeviceRGB(),
			bitmapInfo: self.bitmapInfo.rawValue
		) else { fatalError() }
		
		context.interpolationQuality = .default
		context.draw(self, in: CGRect(origin: .zero, size: targetSize))
		return context.makeImage() ?? self
	}
	// Source - https://stackoverflow.com/a/31314494
	// Posted by Kirit Modi, modified by community. See post 'Timeline' for change history
	// Retrieved 2026-12-07, License - CC BY-SA 4.0

	 
}
