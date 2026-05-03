//
//  SendableUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/27/26.
//

import SwiftUI

actor CurrentUserManager {
    
    func updateDatabase(userinfo: MyClass) { // actor function (acotr is async)
        
    }
}

class MyClass: @unchecked Sendable {
    private var name: String
    
    private let queue = DispatchQueue(label: "com.MyApp.MyDataManager")

    
    init(name: String) {
        self.name = name
    }
    
    func updateName(newName: String) {
        queue.sync {
            self.name = newName
        }
    }
    
}

class SendableViewModel: ObservableObject {
    
    let manager = CurrentUserManager()
    init() {}
    
    func updateCurrentUserInfo() async {
        
        let info = MyClass(name: "Antonio")
        await manager.updateDatabase(userinfo: info)
    }
    
}

struct SendableUI: View {
    
    
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
            .task {
                
            }
    }
}

#Preview {
    SendableUI()
}
