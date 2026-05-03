//
//  StructClassActorUI.swift
//  SwiftfulConcurrency
//
//  Created by Antonio Gargiulo on 4/19/26.
//

import SwiftUI


// Shared Data Managers
actor StructClassActorUIDataManager {
    
    func getDataFromDatabase() {
        
    }
    
}

// ViewModel
class StructClassActorUIViewModel : ObservableObject {
    
    @Published var title: String = ""
    
    init() {
        print("ViewModel INIT")
    }
    
}


struct StructClassActorUI: View {
    
    @StateObject private var vm = StructClassActorUIViewModel()
    let isActive: Bool
    
    init(isActive: Bool) {
        self.isActive = isActive
        print("View INIT")
    }
    
    var body: some View {
        Text("Hello, World!")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
            .background(isActive ? Color.red : Color.blue)
            .onAppear {
//                runTest()
            }
    }
}

struct StructClassActorUIHomeView: View {
    
    @State private var isActive : Bool = false
    
    var body: some View {
        StructClassActorUI(isActive: isActive)
            .onTapGesture {
                isActive.toggle()
            }
    }
    
}



#Preview {
    StructClassActorUI(isActive: true)
}


struct myStruct {
    var title: String // mutable struct w/ this var property
}


extension StructClassActorUI {
    
    private func runTest() {
        print("Test Started")
        structTest1()
        printDivider()
        classTest1()
        printDivider()
        actorTest1()
        
//        structTest2()
//        printDivider()
//        classTest2()
    }
    
    private func printDivider() {
        print("""
            
            
            _________________
            
            
            """)
    }
    
    
    private func structTest1() {
        print("struct test  1")
        
        let objectA = myStruct(title: "Starting Title")
        print(" Object A: ", objectA.title)
        
        print("passed the VALUES of objectA to objectB")
        var objectB = objectA
        print(" Object B: ", objectB.title)
        
        objectB.title = "Second Title"
        print("object b title changed")
        
        
        print(" Object A: ", objectA.title)
        print(" Object B: ", objectB.title)

    }
    
    private func classTest1() {
        print("class test 1")

        
        let objectA = myClass(title: "Starting Title")
        print(" Object A: ", objectA.title)
        
        print("passed the REFERENCE of objectA to objectB")
        let objectB = objectA
        print(" Object B: ", objectB.title)
        
        objectB.title = "Second Title"
        print("object b title changed")
        
        
        print(" Object A: ", objectA.title)
        print(" Object B: ", objectB.title)
        
        
    }
    
    private func actorTest1() {
        Task {
            print("actor test 1")
            
            let objectA = MyActor(title: "Starting Title")
            await print(" Object A: ", objectA.title)
            
            print("passed the REFERENCE of objectA to objectB")
            let objectB = objectA
            await print(" Object B: ", objectB.title)
            
            await objectB.updateTitle(newTitle: "Second Title")
            print("object b title changed")
            
            
            await print(" Object A: ", objectA.title)
            await print(" Object B: ", objectB.title)
        }
        
    }
        
        
}

// This is an immutable struct
struct CustomStruct {
    let title: String // keeping this a lot to kepe this immutable
    
    func updateTitle(newTitle: String) -> CustomStruct {
        return CustomStruct(title: newTitle)
    }
}

struct MutatingStruct {
    private(set) var title: String
    
    init(title: String) {
        self.title = title
    }
    
    mutating func updateTitle(newTitle: String) {
        title = newTitle
    }
    
}


extension StructClassActorUI {
    
    
    
    private func structTest2() {
        
        print("struct test 2")
        
        // used the old sruct which har VAR title - easy to change / "mutate"
        var struct1 = myStruct(title: "Title1")
        print("Struct 1: ", struct1.title)
        struct1.title = "Title2"
        print("Struct 1: ", struct1.title)
        
        // now using an immutable struct - manually creating the new struct
        var struct2 = CustomStruct(title: "Title1")
        print("Struct 2: ", struct2.title)
        struct2 = CustomStruct(title: "Title2")
        print("Struct 2: ", struct2.title)
        
        // immutable struct - using function
        var struct3 = CustomStruct(title: "Title1")
        print("Struct 3: ", struct3.title)
        struct3 = struct3.updateTitle(newTitle: "Title2")
        print("Struct 3: ", struct3.title)

        
        // mutable struct with mutating function
        var struct4 = MutatingStruct(title: "Title1")
        print("Struct 4: ", struct4.title)
        struct4.updateTitle(newTitle: "Title2")
        print("Struct 4: ", struct4.title)


    }
    
    class myClass {
        var title : String
        
        init(title: String) {
            self.title = title
        }
        
        func updateTitle(newTitle: String) {
            title = newTitle
        }
    }
    
    actor MyActor {
        var title : String
        
        init(title: String) {
            self.title = title
        }
        
        func updateTitle(newTitle: String) {
            title = newTitle
        }
    }
}


extension StructClassActorUI {
    
    private func classTest2() {
        
        print("class test 2")
        
        let class1 = myClass(title: "Title1")
        print("Class1: ", class1.title)
        class1.title = "Title2"
        print("Class1: ", class1.title)
        
        let class2 = myClass(title: "Title1")
        print("Class2: ", class2.title)
        class2.updateTitle(newTitle: "Title2")
        print("Class2: ", class2.title)

    }
    
    
}
