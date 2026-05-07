//
//  SearchableUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 5/3/26.
//

import SwiftUI
import Combine

struct Restaurant: Identifiable, Hashable {
    let id: String
    let title: String
    let cuisine : CuisineOption
    
    
}

enum CuisineOption: String {
    case american, italian, japanese
}


final class RestaurantManager {
    
    
    func getAllRestaurants() async throws -> [Restaurant] {
        [
            Restaurant(id: "1", title: "Burger Shack", cuisine: .american),
            Restaurant(id: "2", title: "Pasta Palace", cuisine: .italian),
            Restaurant(id: "3", title: "Sushi Heaven", cuisine: .japanese),
            Restaurant(id: "4", title: "Local market", cuisine: .american)
        ]
    }
}


@MainActor
final class SearchableViewModel: ObservableObject {
    
    
    let manager = RestaurantManager() // make a reference to the class

    @Published private(set) var allRestaurants: [Restaurant] = []
    @Published private(set) var filteredRestaurants: [Restaurant] = [] // subset for search
    
    @Published var searchtext: String = ""
    @Published var searchScope: SearchScopeOptions = .all
    @Published private(set) var allSearchScopes: [SearchScopeOptions] = []
    private var cancellables: Set<AnyCancellable> = []
    var isSearching: Bool {
        !searchtext.isEmpty
    }
    
    // custom enum for search scope
    enum SearchScopeOptions: Hashable {
        case all
        case cuisine(option: CuisineOption)
        
        var title : String {
            switch self {
            case .all: return "All"
            case .cuisine(option: let option): return option.rawValue.capitalized
            }
        }
    }
    
    init() {
        addSubscrubers()
    }
    
    private func addSubscrubers() {
        $searchtext
            .combineLatest($searchScope)
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .sink { [weak self] (searchText, searchScope) in
                self?.filterRestaurants(searchText: searchText, searchScope: searchScope)
            }
            .store(in: &cancellables)
    }
    
    private func filterRestaurants(searchText: String, searchScope: SearchScopeOptions) {
        
        guard !searchtext.isEmpty else {
            filteredRestaurants = []
            self.searchScope = .all
            return
        }
        // if pass guard continue down here
        
        
        // Filter on Search Scope
        var restaurantsInScope = allRestaurants
        switch searchScope {
            case .all:
                break
            case .cuisine(option: let option):
            restaurantsInScope = allRestaurants.filter( { $0.cuisine == option } )
        }
        
        
        // Filter on search text
        let search = searchtext.lowercased()
        filteredRestaurants = restaurantsInScope.filter { restaurant in // use in scope instead of allRestaurants
            let titleCountainsSearch = restaurant.title.lowercased().contains(search)
            let cuisineCountainsSearch = restaurant.cuisine.rawValue.lowercased().contains(search)
            return titleCountainsSearch || cuisineCountainsSearch
        }
        
        
    }
    
    func loadRestaurants() async {
        do {
            allRestaurants = try await manager.getAllRestaurants()
            
            // for Search scope - when we get allRestaurants array - mapp all restaurants to their cuisine...
            let allCuisines = Set(allRestaurants.map { $0.cuisine }) // so now have SET of cuisines (duplicates removed)
            allSearchScopes = [.all] + allCuisines.map({ SearchScopeOptions.cuisine(option: $0) })
            
        } catch {
            print(error)
        }
    }
    
    
    func getSearchSuggestions() -> [String] {
        var suggestions: [String] = []
        
        let search = searchtext.lowercased()
        if search.contains("pa") {
            suggestions.append("Pasta")
        }
        if search.contains("bu") {
            suggestions.append("Burger")
        }
        if search.contains("su") {
            suggestions.append("Sushi")
        }
        suggestions.append("Market")
        suggestions.append("Grocery")

        suggestions.append(CuisineOption.italian.rawValue.capitalized)
        suggestions.append(CuisineOption.japanese.rawValue.capitalized)
        
        return suggestions
    }
    
    func getRestaurantSuggestions() -> [Restaurant] {
        var suggestions: [Restaurant] = []
        
        let search = searchtext.lowercased()
        if search.contains("ita") {
            suggestions.append(contentsOf: allRestaurants.filter( { $0.cuisine == .italian}))
        }
        
        if search.contains("jap") {
            suggestions.append(contentsOf: allRestaurants.filter( { $0.cuisine == .japanese}))
        }
       
        return suggestions
    }
    
}


struct SearchableUI: View {
    
    @StateObject var vm = SearchableViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ForEach(vm.isSearching ? vm.filteredRestaurants : vm.allRestaurants) { restaurant in
                    NavigationLink(value: restaurant) {
                        restaurantRow(restaurant: restaurant)
                    }
                }
                


            } // END Vstack
            .padding()
        }
        .searchable(text: $vm.searchtext, placement: .navigationBarDrawer, prompt: "Search Restaurants...")
        .searchScopes($vm.searchScope, scopes: {
            ForEach(vm.allSearchScopes, id: \.self) { scope in
                Text(scope.title)
                    .tag(scope)
            }
        })
        .searchSuggestions({
            ForEach(vm.getSearchSuggestions(), id: \.self) { suggestion in
                Text(suggestion)
                    .searchCompletion(suggestion)
            }
            ForEach(vm.getRestaurantSuggestions(), id: \.self) { suggestion in
                NavigationLink(value: suggestion) {
                    Text(suggestion.title)
                }
            }
            
        })
        .navigationTitle("Restaurants")
        .task {
            await vm.loadRestaurants()
        }
        .navigationDestination(for: Restaurant.self) { restaurant in
            Text(restaurant.title.uppercased())
        }
    }
    
    
    
    private func restaurantRow(restaurant: Restaurant) -> some View {
        VStack(alignment: .leading) {
            Text(restaurant.title)
                .font(.headline)
            Text(restaurant.cuisine.rawValue.capitalized)
                .font(.caption)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background ( Color.black.opacity(0.05))
        .tint(.primary)
    }
}

#Preview {
    NavigationStack {
        SearchableUI()
    }
}
