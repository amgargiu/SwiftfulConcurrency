//
//  DownloadImageAsyncUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 3/29/26.
//

import SwiftUI
import Combine


class downloadImaheAsyncmageLoader {
    
    let url = URL(string: "https://picsum.photos/200")!
    
    func handleResponse(data: Data?, response: URLResponse?) -> UIImage? {
        guard
            let data = data,
            let image = UIImage(data: data),
            let response = response as? HTTPURLResponse,
            response.statusCode >= 200 && response.statusCode < 300 else {
                return nil
        }
        // success
        return image
    }
    
    // method 1
    func downloadWithEscaping(completionHandler: @escaping (_ image: UIImage?, _ error: Error?) -> () ) {
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            let image = self?.handleResponse(data: data, response: response)
            completionHandler(image, error)
        }
        .resume()
    }
    
    // method 2
    func downloadWithCombine() -> AnyPublisher<UIImage?, Error> {
        URLSession.shared.dataTaskPublisher(for: url)// SRT DSS
            .map(handleResponse)
            .mapError({ $0 })
            .eraseToAnyPublisher()
    }
    
    //method 3
    func downloadWithAsync() async throws -> UIImage? {
        do {
            let (data, response) = try await URLSession.shared.data(from: url, delegate: nil)
            let image = handleResponse(data: data, response: response) // this returned UIImage
            return image
        } catch {
            throw error
        }
    }
    
    
}


class downloadImageAsyncViewModel: ObservableObject {
    
    @Published var image : UIImage? = nil
    let loader = downloadImaheAsyncmageLoader()
    var cancellables = Set<AnyCancellable>()
    
    func fetchImage() async {
        /*
//        loader.downloadWithEscaping { [weak self] image, error in
//            DispatchQueue.main.async {
//                self?.image = image
//            }
//        }
        
//        loader.downloadWithCombine()
//            .receive(on: DispatchQueue.main)
//            .sink { _ in // receved completion
//                //
//            } receiveValue: { [weak self] image in
//                self?.image = image
//            }
//            .store(in: &cancellables)
         */
        
        let image = try? await loader.downloadWithAsync()
        await MainActor.run { // similar to jumping back on man thread - I guess not needed in 2026...
            self.image = image
        }
    }
}


struct DownloadImageAsyncUI: View {
    
    @StateObject private var vm = downloadImageAsyncViewModel()
    
    var body: some View {
        ZStack {
            if let image = vm.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
        }
        .onAppear {
            Task {
                await vm.fetchImage()
            }
        }
    }
}

#Preview {
    DownloadImageAsyncUI()
}
