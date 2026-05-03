//
//  TaskGroupUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/15/26.
//

import SwiftUI


class TaskGroupDataService {
    
    // using Async Let -> for 4-5 async methods at once
    func fetchImagesWithAsyncLet() async throws -> [UIImage] { // returns array of UIImages
        
        // Create Asynchronous Constants
        async let fetchImage1 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage2 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage3 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage4 = fetchImage(urlString: "https://picsum.photos/300")

        // Create the group variable... single await - use tries - this function should mark as throw
        let (image1, image2, image3, image4) = await (try fetchImage1, try fetchImage2, try fetchImage3, try fetchImage4)
        
        // return array
        return [image1, image2, image3, image4]
        
        
    }
    
    // using TaskGroup -> for 20+ async methods at once
    func fetchImagesWithTaskGroup() async throws -> [UIImage] { // returns array of UIImages
        
        let urlStrings: [String] = [
            "https://picsum.photos/300",
            "https://picsum.photos/300",
            "https://picsum.photos/300",
            "https://picsum.photos/300",
            "https://picsum.photos/300",
        ]
        
        return try await withThrowingTaskGroup(of: UIImage?.self) { group in
            // run tasks that fetch UIImage ad return an array
            var images : [UIImage] = []
            images.reserveCapacity(urlStrings.count)
            
            // add tasks
            
            for urlString in urlStrings {
                group.addTask {
                    try? await self.fetchImage(urlString: urlString)
                }
            }
            
            // wait for all tasks to come back to start for loop
            // Each task we added we added to the group will return a UIImage as specified in of: parameter
            for try await taskResultImage in group {
                if let taskResultImage = taskResultImage {
                    images.append(taskResultImage)
                }
            }

            
            return images
        }
        
        // Create Asynchronous Constants
        async let fetchImage1 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage2 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage3 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage4 = fetchImage(urlString: "https://picsum.photos/300")

        
        // Create the group variable... single await - use tries - this function should mark as throw
        let (image1, image2, image3, image4) = await (try fetchImage1, try fetchImage2, try fetchImage3, try fetchImage4)
        
        // return array
        return [image1, image2, image3, image4]
        
        
    }
    
    
    private func fetchImage(urlString: String) async throws -> UIImage {
        
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let image = UIImage(data: data) {
                return image
            } else {
                throw URLError(.badServerResponse)
            }
        } catch {
            throw error        }
    }
    
}


class TaskGroupViewModel: ObservableObject {
    
    @Published var images : [UIImage] = []
    let manager = TaskGroupDataService() // normally we want to inject this rather than do like this
    
    
    func getImages() async {
        if let images = try? await manager.fetchImagesWithTaskGroup() { // unwrapping this in case of error
            self.images.append(contentsOf: images)
        }
    }
    
}


struct TaskGroupUI: View {
    
    @StateObject private var vm = TaskGroupViewModel()
    let columns: [GridItem] = [
        GridItem(.flexible()),
        GridItem(.flexible())

    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns) {
                    ForEach(vm.images, id: \.self) { image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                    }
                }
            }
            .navigationTitle("Task Group 😉")
            .task {
                await vm.getImages()
            }
        }
    }
}

#Preview {
    TaskGroupUI()
}
