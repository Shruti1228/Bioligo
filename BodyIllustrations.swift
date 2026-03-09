import SwiftUI

// MARK: - Body Layer Image Helper
// This file previously contained Canvas-drawn illustrations.
// Body layers are now loaded from image files in resources/bodylayers/.
// See BodyPageView.swift for the image-based implementation.

// MARK: - Image Aspect Fit Helper
struct BodyLayerImageView: View {
    let imageName: String
    
    var body: some View {
        if let uiImage = loadLayerImage(named: imageName) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            Image(systemName: "photo")
                .font(.system(size: 48))
                .foregroundColor(.secondary.opacity(0.4))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func loadLayerImage(named name: String) -> UIImage? {
        return UIImage(named: name)
    }
}
