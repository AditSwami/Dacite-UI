//
//  UIImage+TabIcon.swift
//  Dacite-UI
//
//  Draws a picture as a small circle for the tab bar, which ignores frames and tints images unless told not to.
//

import UIKit

extension UIImage {
    /// The middle of the picture, filling an upright circle this many points across, at screen scale and in its own colors.
    func circularIcon(diameter: CGFloat) -> UIImage {
        let bounds = CGRect(x: 0, y: 0, width: diameter, height: diameter)
        let fill = max(diameter / size.width, diameter / size.height)
        let drawn = CGSize(width: size.width * fill, height: size.height * fill)
        let origin = CGPoint(x: (diameter - drawn.width) / 2, y: (diameter - drawn.height) / 2)
        return UIGraphicsImageRenderer(bounds: bounds, format: .preferred()).image { _ in
            UIBezierPath(ovalIn: bounds).addClip()
            draw(in: CGRect(origin: origin, size: drawn))   // applies the photo's orientation
        }
        .withRenderingMode(.alwaysOriginal)
    }
}
