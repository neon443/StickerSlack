//
//  UIImage.swift
//  StickerSlack
//
//  Created by neon443 on 04/12/2026.
//

import Foundation
import UIKit

extension UIImage {
	// Source - https://stackoverflow.com/a/31314494
	// Posted by Kirit Modi, modified by community. See post 'Timeline' for change history
	// Retrieved 2026-12-08, License - CC BY-SA 4.0
	func resizeImage(to targetSize: CGSize) -> UIImage {
	   let size = self.size
	   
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
	   self.draw(in: rect)
	   let newImage = UIGraphicsGetImageFromCurrentImageContext()
	   UIGraphicsEndImageContext()
	   
	   return newImage!
   }
}
