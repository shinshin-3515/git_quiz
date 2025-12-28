//
//  ContentView.swift
//  git_quiz
//
//  Created by 松田慎 on 2025/12/29.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]
    @AppStorage("fontSize") private var fontSize: Double = 16
    @State private var showingSettings = false

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        Text("Item at \(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))")
                            .font(.system(size: fontSize))
                    } label: {
                        Text(item.timestamp, format: Date.FormatStyle(date: .numeric, time: .standard))
                            .font(.system(size: fontSize))
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Item", systemImage: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
        } detail: {
            Text("Select an item")
                .font(.system(size: fontSize))
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(fontSize: $fontSize)
        }
    }

    private func addItem() {
        withAnimation {
            let newItem = Item(timestamp: Date())
            modelContext.insert(newItem)
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

private struct SettingsView: View {
    @Binding var fontSize: Double

    var body: some View {
        NavigationStack {
            Form {
                Section("文字サイズ") {
                    VStack(alignment: .leading, spacing: 8) {
                        Slider(value: $fontSize, in: 12...30, step: 1) {
                            Text("文字サイズ")
                        }
                        Text("\(Int(fontSize)) pt")
                            .font(.system(size: fontSize))
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("設定")
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
