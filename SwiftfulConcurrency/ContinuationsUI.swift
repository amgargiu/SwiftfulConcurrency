//
//  ContinuationsUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/16/26.
//

import SwiftUI


class ContinuationNwkManager {
    
    func getData(url: URL) async throws -> Data {
        do {
            let (data, _ ) = try await URLSession.shared.data(from: url)
            return data
        } catch {
            throw error
        }
    }
    
    // new function
    func getData2(url: URL) async throws -> Data {
        
        return try await withCheckedThrowingContinuation { continuation in
            
            URLSession.shared.dataTask(with: url) { data, response, error in
                if let data = data {
                    continuation.resume(returning: data)
                } else if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(throwing: URLError(.badURL))
                }
            }
            .resume()
        }
    }
    
    
    // make our own escaping closure
    func getHeartImageFromDatabase(completionHandler: @escaping (_ image: UIImage) -> Void) {
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            completionHandler(UIImage(systemName: "heart.fill")!)
        }
        
    }
    
    
    // make the above Async
    func getHeartImageFromDatabase() async -> UIImage {
        return await withCheckedContinuation { continuation in
            getHeartImageFromDatabase { image in
                continuation.resume(returning: image)
            }
        }
    }
    
    

}


class ContinuationViewModel : ObservableObject {
    
    @Published var image : UIImage? = nil
    let nwkManager = ContinuationNwkManager()
    
    func getImage() async {
        guard let url = URL(string: "https://picsum.photos/300") else { return }
        
        do {
            // get the data from the nwk function
            let data = try await nwkManager.getData2(url: url)
            // if we get data convert it into an image
            if let image = UIImage(data: data) {
                await MainActor.run {
                    self.image = image
                }
            }
        } catch {
            print(error)
        }
    }
    
    func getHeartImage() async {
        let image = await nwkManager.getHeartImageFromDatabase()
        self.image = image
        
    }
    
}

struct ContinuationsUI: View {
    
    @StateObject var vm = ContinuationViewModel()
    
    var body: some View {
        ZStack {
            if let image = vm.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
        }
        .task {
            await vm.getHeartImage()
        }
    }
}

#Preview {
    ContinuationsUI()
}
