//
//  TaskUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 3/30/26.
//

import SwiftUI


class TaskViewModel: ObservableObject {
    
    @Published var image : UIImage? = nil
    @Published var image2 : UIImage? = nil

    
    func fetchImage() async {
        print("func started")

        try? await Task.sleep(nanoseconds: 5_000_000_000)
        do {
            guard let url = URL(string: "https://picsum.photos/1000") else { return }
            let (data, response) = try await URLSession.shared.data(from: url)
            let image = UIImage(data: data)
            
            await MainActor.run {
                self.image = image
                print("Image returned successfully")
            }
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func fetchImage2() async {
        do {
            guard let url = URL(string: "https://picsum.photos/1000") else { return }
            let (data, response) = try await URLSession.shared.data(from: url)
            let image = UIImage(data: data)
            self.image2 = image
        } catch {
            print(error.localizedDescription)
        }
    }
    
}

struct TaskUIHomeView: View {
    
    var body: some View {
        NavigationView {
            ZStack {
                NavigationLink("Click Me 😒") {
                    TaskUI()
                }
            }
        }
    }
}

struct TaskUI: View {
    
    @StateObject private var vm = TaskViewModel()
    @State private var fetchImageTask : Task<(), Never>? = nil
    
    var body: some View {
        VStack (spacing: 40) {
            if let image = vm.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
            if let image = vm.image2 {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
        }
        .task {
            await vm.fetchImage()
        }
//        .onDisappear {
//            fetchImageTask?.cancel()
//        }
//        .onAppear {
//            fetchImageTask = Task {
//                await vm.fetchImage()
//            }
//            
//            
//            Task {
//                print(Thread.current)
//                print(Task.currentPriority)
//                await vm.fetchImage2()
//            }
//            
//            // priority
//            
//            Task(priority: .low) {
//                await Task.yield()
//                print("low : \(Thread.current) : \(Task.currentPriority)")
//            }
//            Task(priority: .medium) {
//                print("med : \(Thread.current) : \(Task.currentPriority)")
//            }
//            Task(priority: .high) {
//                print("high : \(Thread.current) : \(Task.currentPriority)")
//            }
//            Task(priority: .background) {
//                print("background : \(Thread.current) : \(Task.currentPriority)")
//            }
//            Task(priority: .utility) {
//                print("utility : \(Thread.current) : \(Task.currentPriority)")
//            }
//            Task(priority: .userInitiated) {
//                print("userInitiated : \(Thread.current) : \(Task.currentPriority)")
//            }
//            
//            //Child tasks
//            
//            Task(priority: .userInitiated) {
//                print("userInitiated : \(Thread.current) : \(Task.currentPriority)")
//                
//                Task.detached {
//                    print("userInitiated2 : \(Thread.current) : \(Task.currentPriority)")
//                }
//            }
//        }
    }
}

#Preview {
    TaskUI()
}
