//
//  GlobalActorUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/23/26.
//

import SwiftUI

@globalActor struct myFirstGlobalActor {
    
    static var shared = myNewDataManager()
}

actor myNewDataManager {
    nonisolated
    func getDataFromDatabase() -> [String] {
        return ["One", "Two", "Three", "Four", "Five"]
    }
}

class GlobalActorViewModel: ObservableObject {
    
    @Published var dataArray: [String] = []
    let manager = myFirstGlobalActor.shared
    
    @myFirstGlobalActor
    func getData() async {
        let data = await manager.getDataFromDatabase()
        self.dataArray = data
    }
}


struct GlobalActorUI: View {

    @StateObject private var vm = GlobalActorViewModel()
    var body: some View {
        ScrollView {
            VStack {
                ForEach(vm.dataArray, id: \.self) {
                    Text($0)
                        .font(.headline)
                }
            }
        }
        .task {
            await vm.getData()
        }
    }
}

#Preview {
    GlobalActorUI()
}
