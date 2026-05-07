//
//  AsyncStreamUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/4/26.
//

import SwiftUI

class AsyncStreamDataManager {
    
    
    func getAsyncStream() -> AsyncThrowingStream<Int, Error> {
        AsyncThrowingStream(Int.self) { [weak self] continuation in
            self?.getFakeData { value in
                continuation.yield(value)
                try? Task.checkCancellation()
                print(value)
            } onFinish: { error in
                if let error {
                    continuation.finish(throwing: error)
                } else {
                    continuation.finish()
                }
            }

        }
    }
    
    
    func getFakeData(
        completionHandler: @escaping (_ value: Int) -> (),
        onFinish: @escaping (_ error: Error?) -> ()
    ) {
        let items: [Int] = [1,2,3,4,5,6,7,8,9,10]
        
        for item in items {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(item)) {
                completionHandler(item)
                print("new data \(item)")
                
                // this just call placeholder function where we can call continuation.finish in our AsyncStream (know when)
                if item == items.last! {
                    onFinish(nil)
                }
            } // end DispatchQueue
        } // End for loop
    }
}
@MainActor
final class AsyncStreamViewModel: ObservableObject {
    
    @Published private(set) var currentNumber: Int = 0
    let manager = AsyncStreamDataManager()
    
    func onViewAppear() {
//        manager.getFakeData { [weak self] value in
//            self?.currentNumber = value
//        }
        
        let task = Task {
            do {
                for try await value in manager.getAsyncStream() { // use await sunc async, for await since ar
                    currentNumber = value
                }
            } catch {
                print(error)
            }
        } // End Task
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: {
            task.cancel()
            print("Task Cancelled!")
        })

        
    }
    
}

struct AsyncStreamUI: View {
    
    @StateObject private var vm = AsyncStreamViewModel()
    
    var body: some View {
        Text("\(vm.currentNumber)")
            .onAppear {
                vm.onViewAppear()
            }
    }
}

#Preview {
    AsyncStreamUI()
}
