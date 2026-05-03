//
//  AsyncAwaitUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 3/30/26.
//

import SwiftUI


class AsyncAwaitUIViewModel: ObservableObject {
    
    
    @Published var dataArray : [String] = []
    
    func addTitile1() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.dataArray.append("Title1 : \(Thread.current)")
        }
    }
    
    func addTitile2() {
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) { // starting taks in background thread
            let title2 = "Title2 : \(Thread.current)"
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { // jump back on made thread to edit UI
                self.dataArray.append(title2)
                
                let title3 = "Title3 : \(Thread.current)"
                self.dataArray.append(title3)
            }
        }
    }
    
    
    
    func addAuthor1() async{
        let author1 = "Author1 : \(Thread.current)"
        self.dataArray.append(author1)
        
        try? await Task.sleep(nanoseconds: 2_000_000_000) // for nick this brought us to BG thread
        
        let author2 = "Author2 : \(Thread.current)" // for nick this was in background
        await MainActor.run {
            self.dataArray.append(author2) // he jumped onto main to update UI - 2026 didnt need to that
        }

    }
    
    func addSomething() async {
        
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        let some1 = "some1 : \(Thread.current)" // for nick this was in background
        self.dataArray.append(some1)
                
        let some2 = "some2 : \(Thread.current)"
        self.dataArray.append(some2)
    }



}

struct AsyncAwaitUI: View {
    
    @StateObject var vm =  AsyncAwaitUIViewModel()
    
    
    var body: some View {
        List {
            ForEach(vm.dataArray, id: \.self) { data in
                Text(data)
            }
        }
        .onAppear {
            Task {
                await vm.addAuthor1()
                await vm.addSomething()
            }
//            vm.addTitile1()
//            vm.addTitile2()
        }
    }
}

#Preview {
    AsyncAwaitUI()
}
