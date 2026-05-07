//
//  PhotoPickerUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/4/26.
//

import SwiftUI
import PhotosUI

@MainActor
final class PhotoPickerViewModel: ObservableObject {
    
    // One Image
    @Published private(set) var selectedImage: UIImage? = nil
    @Published var imageSelection : PhotosPickerItem? = nil {
        didSet {
            setImage(from: imageSelection)
        }
    }
    
    // Multiple images
    @Published private(set) var selectedImages: [UIImage] = []
    @Published var imageSelections : [PhotosPickerItem] = [] {
        didSet {
            setImages(from: imageSelections)
        }
    }
    
    
    private func setImage(from selection: PhotosPickerItem?) {
        guard let selection else { return }
        
        Task {
//            if let data = try? await selection.loadTransferable(type: Data.self) {
//                if let uiImage = UIImage(data: data) {
//                    selectedImage = uiImage
//                    return
//                }
//            }
            
            // do it again with do-catch - catch the error
            do {
                let data = try await selection.loadTransferable(type: Data.self)
                guard let data,
                    let uiImage = UIImage(data: data) else {
                    throw URLError(.badServerResponse)
                }
                selectedImage = uiImage
                
            } catch {
                print(error)
            }
            
            
        }
    }
    
    private func setImages(from selections: [PhotosPickerItem]) {
        
        Task {
            var images : [UIImage] = []
            for selection in selections {
                if let data = try? await selection.loadTransferable(type: Data.self) {
                    if let uiImage = UIImage(data: data) {
                        images.append(uiImage)
                    }
                }
            }
            
            self.selectedImages = images
        }
    }
    
    
    
    
}



struct PhotoPickerUI: View {
    
    @StateObject var vm = PhotoPickerViewModel()
    
    var body: some View {
        VStack(spacing: 40) {
            Text("hello")
            
            if let image = vm.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width:200, height: 200)
                    .cornerRadius(10)
            }
            
            PhotosPicker(selection: $vm.imageSelection, matching: .images) {
                Text("Open the photo picker!")
                    .foregroundColor(Color.red)
            }
            
            
            // Multiple images
            
            if !vm.selectedImages.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(vm.selectedImages, id: \.self) { image in
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 50, height: 50)
                                .cornerRadius(1)
                        }
                    }
                }
            }
            
            PhotosPicker(selection: $vm.imageSelections, matching: .images) {
                Text("Open the photoSS picker!")
                    .foregroundColor(Color.red)
            }
        }
    }
}

#Preview {
    PhotoPickerUI()
}
