//
//  ReferencesUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/3/26.
//

import SwiftUI


final class ReferencesUIDataService {
    
    @Published var data: String = "Some Title"
    
    
    func getData() async -> String {
        return "Updated data"
    }
}

final class ReferencesUIViewModel : ObservableObject {
    
    @Published var data: String = "Some Title"
    let dataService = ReferencesUIDataService()
    
    private var someTask: Task<(), Never>? = nil
    private var tasks: [Task<(), Never>] = []

    func cancelTasks() {
        someTask?.cancel()
        someTask = nil
        
        tasks.forEach({$0.cancel()})
        tasks = []
    }
    
    
    // implies a strong reference
    func updateData() {
        Task {
            data = await dataService.getData()
        }
    }
    
    // implies a strong reference
    func updateData2() {
        Task {
            self.data = await dataService.getData()
        }
    }
    
    // implies a strong reference
    func updateData3() {
        Task { [self] in
            self.data = await dataService.getData()
        }
    }
    
    // implies a weak reference
    func updateData4() {
        Task { [weak self] in
            if let data = await self?.dataService.getData() {
                self?.data = data
            }
        }
    }
    
    // Dont jeed to manage weak / strong - just manage the tasks
    func updateData5() {
        let someTask = Task {
            self.data = await dataService.getData()
        }
    }
    
    func updateData6() {
        let task1 = Task {
            self.data = await dataService.getData()
        }
        tasks.append(task1)
        
        let task2 = Task {
            self.data = await dataService.getData()
        }
        tasks.append(task2)

    }
    
    // purposefully do not cancel tasks here to keep strong references
    func updateData7() {
        Task {
            self.data = await dataService.getData()
        }
        
        Task.detached {
            self.data = await self.dataService.getData()
        }
    }
    
    func updateData8() async {
        Task {
            self.data = await dataService.getData()
        }
    }
    
}


struct ReferencesUI: View {
    
    @StateObject private var vm = ReferencesUIViewModel()
    
    var body: some View {
        Text(vm.data)
            .onAppear {
                vm.updateData()
            }
            .onDisappear {
                vm.cancelTasks()
            }
            .task {
                await vm.updateData8()
            }
    }
}

#Preview {
    ReferencesUI()
}
