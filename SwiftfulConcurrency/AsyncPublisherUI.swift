//
//  AsyncPublisherUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/29/26.
//

import SwiftUI


actor AsyncPublisherUIDataManager {
    
    @Published var myData : [String] = []
    
    func addData() async {
        myData.append("Apple")
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        myData.append("Banana")
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        myData.append("Orange")
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        myData.append("Watermelon")
    }
    
}



class AsyncPublisherUIViewModel: ObservableObject {
    
    @MainActor @Published var datatArray : [String] = []
    let manager = AsyncPublisherUIDataManager()
    
    init() {
        addSubsribers()
    }
    
    private func addSubsribers() { // use to connect @Published var in DataManager to the VM
        Task {
            for await value in manager.$myData.values {
                await MainActor.run {
                    self.datatArray = value
                }
            }
        }
    }

    func start() async {
        await manager.addData()
    }
    
}


struct AsyncPublisherUI: View {
    
    @StateObject var vm = AsyncPublisherUIViewModel()
    
    var body: some View {
        ScrollView {
            VStack {
                ForEach(vm.datatArray, id: \.self) { item in
                    Text(item)
                        .font(.headline)
                }
            }
        }
        .task {
            await vm.start()
        }
    }
}

#Preview {
    AsyncPublisherUI()
}
