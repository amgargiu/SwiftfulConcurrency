//
//  DoCatchTryThrowsUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 3/28/26.
//

import SwiftUI


// do-catch statement
// try
// throws


// Data Manager Class

class DoCatchTryThrowsUIDatatManager {
    
    let isActive: Bool = true
    
    
    func getTitle() -> (title: String?, error: Error?) {
        
        if isActive {
            return ("new text", nil)
        } else {
            return (nil, URLError(.badURL))
        }
    }
    
    
    // Improve by using Result type
    
    func getTitle2() -> Result<String, Error> { // generic type - need to provide the success type and failure type
        if isActive {
            return .success("new text")
        } else {
            return .failure(URLError(.appTransportSecurityRequiresSecureConnection))
        }
        
    }
    
    
    func getTitle3() throws -> String { // generic type - need to provide the success type and failure type
        
        if isActive {
            return "new text"
        } else {
            throw URLError(.badServerResponse)
        }
    }
    
    
    func getTitle4() throws -> String {
        if isActive {
            return "final text"
        } else {
            throw URLError(.badServerResponse)
        }
    }
    
}


// ViewModel class

class DoCatchTryThrowsUIViewModel: ObservableObject {
    
    @Published var text = "Startng text"
    let manager = DoCatchTryThrowsUIDatatManager() // not standard - will use dependency injection (advancedvideo)
    
    func fetchTitle() {
        
        
        // getTitle() returns String or tuple String? Error? -------------------------------------
        /*
        let returnedValue = manager.getTitle()
        if let newTitle = returnedValue.title {
            self.text = newTitle
        } else if let error = returnedValue.error {
            self.text = error.localizedDescription
        }
         */
        
        // getTitle2() using Result w/ succes & failure more clear -------------------------------
        /*
         if we call this func - it's going to give either a success or failure
         no longer giving us both types and e have to manager to see which one came back...
        
        let result = manager.getTitle2()
        
        switch result {
            case .success(let newTitle):
                self.text = newTitle
            case .failure(let error):
                self.text = error.localizedDescription
        }
         */
        
        // getTitle3() using throws --------------------------------------------------------------
        
        let newTitle = try? manager.getTitle3()
        if let newTitle = newTitle {
            self.text = newTitle
        }
        
        // KEY
        // if we use an optional try - don't need to use do-catch - no error to catch - just marked nil
        
//        do {
//            let newTitle = try manager.getTitle3()
//            self.text = newTitle
//            
//            let finalTitle = try manager.getTitle4()
//            self.text = finalTitle
//            
//        } catch let error {
//            self.text = error.localizedDescription
//        }
        
    }
    
    
}


struct DoCatchTryThrowsUI: View {
    
    @StateObject private var vm = DoCatchTryThrowsUIViewModel()
    
    
    var body: some View {
        Text(vm.text)
            .frame(width: 300, height: 200)
            .background(Color.blue)
            .onTapGesture {
                vm.fetchTitle()
            }
    }
}

#Preview {
    DoCatchTryThrowsUI()
}
