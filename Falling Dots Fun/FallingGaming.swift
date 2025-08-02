import SwiftUI
import Foundation

struct FallingEntryScreen: View {
    @StateObject private var loader: FallingWebLoader

    init(loader: FallingWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            FallingWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                FallingProgressIndicator(value: percent)
            case .failure(let err):
                FallingErrorIndicator(err: err) // err теперь String
            case .noConnection:
                FallingOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct FallingProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            FallingLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct FallingErrorIndicator: View {
    let err: String // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct FallingOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
