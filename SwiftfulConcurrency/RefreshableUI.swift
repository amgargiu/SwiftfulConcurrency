//
//  RefreshableUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/3/26.
//

import SwiftUI

final class RefreshableDataService {
    
    func getData() async throws -> [String] {
        try? await Task.sleep(nanoseconds: 5_000_000_000)
        return ["Apple", "Banana", "Orange"].shuffled()
    }
    
}

@MainActor
final class RefreshableViewModel: ObservableObject {
    
    @Published private(set) var items: [String] = []
    let manager = RefreshableDataService()
    
    func loadData() async {
        do {
            items = try await manager.getData()
        } catch {
            print(error)
        }
    }
}

struct RefreshableUI: View {
    
    @StateObject var vm = RefreshableViewModel()
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    ForEach(vm.items, id: \.self) { item in
                        Text(item)
                    }
                }
                    
            }
            .refreshable {
                await vm.loadData()
            }
            .navigationTitle(Text("Refreshable"))
            .task {
                await vm.loadData()
            }
        }
    }
}

#Preview {
    RefreshableUI()
}
