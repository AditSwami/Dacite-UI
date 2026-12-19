//
//  Data+Thumbnail.swift
//  Dacite-UI
//
//  Shrinks image data to a small JPEG, so a 12 MP photo doesn't sit on disk as a profile picture.
//

import Foundation
import ImageIO
import UniformTypeIdentifiers

extension Data {
    /// A JPEG whose longest side is at most `maxPixels`, or nil if this isn't an image.
    func jpegThumbnail(maxPixels: Int, quality: Double = 0.85) -> Data? {
        guard let source = CGImageSourceCreateWithData(self as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,   // respect the photo's orientation
            kCGImageSourceThumbnailMaxPixelSize: maxPixels,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }
}
