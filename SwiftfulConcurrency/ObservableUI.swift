//
//  ObservableUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/7/26.
//

import SwiftUI


actor TitleDatabase {
    func getNewTitle() -> String {
        "some other updated title"
    }
}

@MainActor
@Observable class ObservableVuewModel {
    @MainActor var title: String = "Start title!"
    @ObservationIgnored let database =  TitleDatabase()
    
    func updateTitle() async {
        self.title = await database.getNewTitle()
        print(Thread.current)
    }
    
    
}



struct ObservableUI: View {
    
    @State private var vm = ObservableVuewModel()
    
    
    var body: some View {
        Text(vm.title)
            .task {
                await vm.updateTitle()
            }
    }
}

#Preview {
    ObservableUI()
}
