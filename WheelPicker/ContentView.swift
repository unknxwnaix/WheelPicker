//
//  ContentView.swift
//  WheelPicker
//
//  Created by Maxim Dmitrochenko on 8/12/25.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedValue: Int = 50
    var body: some View {
        NavigationStack {
            VStack {
                Text("Selected Value: \(selectedValue)")
                    .onTapGesture {
                        selectedValue = 39
                    }
                
                Spacer(minLength: 0)
                
                WheelPickerView(range: 5...100, selectedValue: $selectedValue) { currentValue in
                    Text(String(currentValue))
                        .font(.system(size: 60))
                        .fontWeight(.bold)
                        .fontDesign(.rounded)
                        .contentTransition(.numericText())
                        .animation(.bouncy, value: currentValue)
                }
                
            }
            .padding(20)
            .navigationTitle("Wheel Picker")
        }
    }
}

#Preview {
    ContentView()
}
