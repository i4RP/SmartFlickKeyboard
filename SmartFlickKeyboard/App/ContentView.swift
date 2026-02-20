import SwiftUI

struct ContentView: View {
    @State private var testText: String = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "keyboard")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)

                Text("Smart Flick Keyboard")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("英文入力時に自動で文法修正を提案するキーボード")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 16) {
                    SetupStepView(
                        number: 1,
                        title: "設定アプリを開く",
                        description: "設定 → 一般 → キーボード → キーボード"
                    )
                    SetupStepView(
                        number: 2,
                        title: "新しいキーボードを追加",
                        description: "「新しいキーボードを追加」をタップし、\n「SmartFlick」を選択"
                    )
                    SetupStepView(
                        number: 3,
                        title: "フルアクセスを許可",
                        description: "文法修正機能のため「フルアクセスを許可」をオンにしてください"
                    )
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                .cornerRadius(12)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 8) {
                    Text("テスト入力")
                        .font(.headline)
                    TextField("ここに入力してキーボードをテスト...", text: $testText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                }
                .padding(.horizontal)

                Spacer()

                Button(action: openKeyboardSettings) {
                    Label("キーボード設定を開く", systemImage: "gear")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationBarHidden(true)
        }
    }

    private func openKeyboardSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

struct SetupStepView: View {
    let number: Int
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Color.blue)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
