import SwiftUI
import PhotosUI

struct HomeView: View {
    @ObservedObject var vm: AppViewModel
    @State private var selectedItem: PhotosPickerItem?
    @State private var uiImage: UIImage?
    @State private var ocrLines: [String] = []
    @State private var items: [LineItem] = []

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HeaderView()
                ReceiptCard(image: uiImage)
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Add Receipt Photo", systemImage: "photo.on.rectangle")
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.ambienceAccentLight.opacity(0.15)))
                }
                .onChange(of: selectedItem) { new in
                    Task {
                        if let data = try? await new?.loadTransferable(type: Data.self), let img = UIImage(data: data) {
                            uiImage = img
                            ocrLines = try await extractLines(from: img)
                        }
                    }
                }

                if !ocrLines.isEmpty {
                    VStack(alignment: .leading) {
                        Text("OCR Preview").font(.headline).foregroundColor(.ambiencePrimaryLight)
                        ForEach(ocrLines, id: \.[0]) { line in Text(line).font(.caption) }
                        Button("Send to Server") { Task { await sendReceipt() } }
                            .buttonStyle(.borderedProminent).tint(Color.ambienceAccentLight)
                    }.padding().background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground)).shadow(radius: 2))
                }

                if !items.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Categorized Items").font(.headline).foregroundColor(.ambiencePrimaryLight)
                        ForEach($items) { $item in
                            HStack {
                                VStack(alignment: .leading) {
                                    TextField("Description", text: $item.description)
                                    TextField("Amount", value: Binding(get: { item.amount ?? 0 }, set: { item.amount = $0 }), formatter: NumberFormatter.currency)
                                }
                                Spacer()
                                VStack {
                                    TextField("Category", text: Binding(get: { item.category ?? "" }, set: { item.category = $0 }))
                                    TextField("Subcat", text: Binding(get: { item.subcategory ?? "" }, set: { item.subcategory = $0 }))
                                }.frame(width: 160)
                            }.padding().background(RoundedRectangle(cornerRadius: 10).fill(Color(.secondarySystemBackground)))
                        }
                        Button("Save Corrections") { Task { await saveCorrections() } }
                            .buttonStyle(.borderedProminent).tint(Color.ambienceAccentLight)
                    }.padding()
                }
            }.padding()
        }
        .navigationTitle("Home")
    }

    func sendReceipt() async {
        guard let uiImage = uiImage else { return }
        do {
            let (uploadUrl, publicUrl) = try await NetworkManager.shared.presign(filename: "receipt.jpg")
            if let data = uiImage.jpegData(compressionQuality: 0.8) {
                try await NetworkManager.shared.uploadImage(to: uploadUrl, imageData: data)
            }
            let returned = try await NetworkManager.shared.processReceipt(householdId: vm.householdId, lines: ocrLines, imageUrl: publicUrl.absoluteString)
            DispatchQueue.main.async { self.items = returned }
        } catch {
            print("error", error)
        }
    }

    func saveCorrections() async {
        // implement save corrections to backend
    }
}

struct HeaderView: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Total Balance").font(.caption)
                Text("$1,234.56").font(.title).bold().foregroundColor(.ambiencePrimaryLight)
            }
            Spacer()
            Button(action: {}) {
                Image(systemName: "plus.circle").font(.title)
            }
        }.padding().background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground)).shadow(radius: 2))
    }
}

struct ReceiptCard: View {
    var image: UIImage?
    var body: some View {
        VStack(alignment: .leading) {
            Text("Latest Receipt").font(.headline).foregroundColor(.ambiencePrimaryLight)
            if let img = image {
                Image(uiImage: img).resizable().scaledToFit().frame(height: 160).cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8).fill(Color(.tertiarySystemFill)).frame(height: 160).overlay(Text("No receipt yet").foregroundColor(.secondary))
            }
        }.padding().background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemBackground)).shadow(radius: 2))
    }
}

extension NumberFormatter {
    static var currency: NumberFormatter {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        return f
    }
}
