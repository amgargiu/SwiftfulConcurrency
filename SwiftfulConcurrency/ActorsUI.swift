//
//  ActorsUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/21/26.
//

import SwiftUI

// 1 - what was the problem the actor is solving
// 2 - how was the problem solved prior to acotrs
// 3 - Actors can solve the problem


class MyDataManager {
    
    static let instance = MyDataManager() // single instnce for whole app
    private init() { }
    
    // Simulate some data in our app
    var data: [String] = []
    private let queue = DispatchQueue(label: "com.MyApp.MyDataManager")
    
    func getRandomData(completionHandler: @escaping (_ title: String?) -> Void) {
        queue.async { // making it thread safe
            self.data.append(UUID().uuidString)
            print(Thread.current)
            completionHandler(self.data.randomElement())
        }
    }
}

actor MyActorDataManager {
    
    static let instance = MyActorDataManager() // single instnce for whole app
    private init() { }
    
    // Simulate some data in our app
    var data: [String] = []
    
    // dont need queue - actor is thread safe
    func getRandomData() -> String? {
        self.data.append(UUID().uuidString)
        print(Thread.current)
        return self.data.randomElement()
    }
    
    
    nonisolated
    func getSavedData() -> String {
        return "heelloo"
    }
}

struct HomeView: View {
    
    let manager = MyActorDataManager.instance
    @State private var text: String = ""
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.8).ignoresSafeArea(edges: .all)
            
            Text(text)
                .font(.headline)
        }
        .onAppear {
            let newString = manager.getSavedData() // nonisolated function means don't need to await to use - call like normal class
        }
        .onReceive(timer) { _ in
            Task {
                if let data = await manager.getRandomData() { // data is value stored from function return
                    await MainActor.run {
                        self.text = data
                    }
                }
            }
            
            
            // call a function in shared class (this func will be shared w/ this view + BrowseView)
//            DispatchQueue.global(qos: .background).async {
//                manager.getRandomData { title in
//                    if let data = title {
//                        DispatchQueue.main.async {
//                            text = data
//                        }
//                    }
//                }
//            }
            
        }
    }
}

struct BrowseView: View {
    
    let manager = MyActorDataManager.instance
    @State private var text: String = ""
    let timer = Timer.publish(every: 0.01, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color.yellow.opacity(0.8).ignoresSafeArea(edges: .all)
            
            Text(text)
                .font(.headline)
        }
        .onReceive(timer) { _ in
            // call a function in shared class (this func will be shared w/ this view + BrowseView)
            
            Task {
                if let data = await manager.getRandomData() {
                    await MainActor.run {
                        self.text = data
                    }
                }
            }
            //            DispatchQueue.global(qos: .default).async {
            //                manager.getRandomData { title in
            //                    if let data = title {
            //                        DispatchQueue.main.async {
            //                            text = data
            //                        }
            //                    }
            //                }
            //            }
        }
    }
}



struct ActorsUI: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            
            BrowseView()
                .tabItem {
                    Label("Browse", systemImage: "magnifyingglass")
                }
        }
    }
}

#Preview {
    ActorsUI()
}
