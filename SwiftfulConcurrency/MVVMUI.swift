//
//  MVVMUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/3/26.
//

import SwiftUI


final class MyManagerClass {
    
    
    func getData() async throws -> String {
        "some Data"
    }
    
}


actor MyManagerActor {
    
    
    
    func getData() async throws -> String {
        "some Data"
    }
}


@MainActor
final class MVVMUIViewModel: ObservableObject {
    
    let managerClass = MyManagerClass()
    let managerActor = MyManagerActor()
    
    @Published private(set) var myData: String = "Starting Text"
    
    private var tasks : [Task<Void, Never>] = []
    func cancelTasks() {
        tasks.forEach({ $0.cancel() })
        tasks = []
            
    }
    
    
    // keep this synchrnous - not async - insetad open a Task - so UI can remian synchrnous when calling VM
    func onCallToActionButtonPressed() {
        let task = Task {
            do {
//                self.myData = try await managerClass.getData() // was an issue before sticky actor post await
                myData = try await managerActor.getData() // was an issue before sticky actor post await
                // used to have to await MainActor.run { } to update @Published
            } catch {
                print(error)
            }
        }
        tasks.append(task)
    }
    
}


struct MVVMUI: View {
    
    @StateObject var vm = MVVMUIViewModel()
    
    var body: some View {
        Button(vm.myData) {
            vm.onCallToActionButtonPressed()
        }
        .onDisappear {
            vm.cancelTasks()
        }
    }
}

#Preview {
    MVVMUI()
}
