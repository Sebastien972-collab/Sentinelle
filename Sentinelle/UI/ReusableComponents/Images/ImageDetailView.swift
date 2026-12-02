//
//  ImageDetailView.swift
//  Sentinelle
//
//  Created by Sebby on 16/12/2024.
//

import SwiftUI

struct ImageDetailView: View {
    let journal: Journal
    @State private var currentIndex: Int
    @State private var isControlsVisible: Bool = true
    @Environment(\.dismiss) private var dismiss

    private let feedback = UISelectionFeedbackGenerator()

    init(journal: Journal, currentIndex: Int = 0) {
        self.journal = journal
        _currentIndex = State(initialValue: currentIndex)
    }

    private var uiImages: [UIImage] {
        journal.imageData.compactMap { UIImage(data: $0) }
    }

    private var currentImageData: Data? {
        guard currentIndex >= 0, currentIndex < journal.imageData.count else {
            return nil
        }
        return journal.imageData[currentIndex]
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isControlsVisible.toggle()
                    }
                }

            TabView(selection: $currentIndex) {
                ForEach(uiImages.indices, id: \.self) { index in
                    ZoomableScrollView {
                        Image(uiImage: uiImages[index])
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onChange(of: currentIndex) { _, _ in
                feedback.selectionChanged()
            }

            VStack {
                headerOverlay
                Spacer()
                if isControlsVisible && !uiImages.isEmpty {
                    thumbnailBar
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            feedback.prepare()
            if uiImages.isEmpty {
                dismiss()
                return
            }
            currentIndex = min(max(currentIndex, 0), uiImages.count - 1)
        }
    }

    private var headerOverlay: some View {
        HStack(alignment: .top) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                Text("\(currentIndex + 1) / \(uiImages.count)")
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                Text(journal.dateFormated())
                    .font(.caption2)
                    .textCase(.uppercase)
                    .opacity(0.7)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            
            Spacer()
            
            if let currentImageData {
                ShareLink(item: currentImageData, preview: SharePreview("Photo du journal")) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .padding(12)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
            } else {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 18, weight: .semibold))
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .opacity(0.4)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal)
        .padding(.top, 50)
        .opacity(isControlsVisible ? 1 : 0)
    }

    private var thumbnailBar: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(uiImages.indices, id: \.self) { index in
                        thumbnailItem(index: index)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .onChange(of: currentIndex) { _, newValue in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
        .background(.ultraThinMaterial.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal, 10)
        .padding(.bottom, 30)
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.1), lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private func thumbnailItem(index: Int) -> some View {
        let isSelected = currentIndex == index
        
        Image(uiImage: uiImages[index])
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: isSelected ? 55 : 42, height: isSelected ? 55 : 42)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? .white : .clear, lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.0 : 0.9)
            .opacity(isSelected ? 1.0 : 0.6)
            .onTapGesture {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    currentIndex = index
                }
            }
            .animation(.interactiveSpring, value: currentIndex)
    }
}

// MARK: - Moteur de Zoom Pro avec Double Tap
struct ZoomableScrollView<Content: View>: UIViewRepresentable {
    private var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.delegate = context.coordinator
        scrollView.maximumZoomScale = 5.0
        scrollView.minimumZoomScale = 1.0
        scrollView.bouncesZoom = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false

        let hostedView = context.coordinator.hostingController.view!
        hostedView.translatesAutoresizingMaskIntoConstraints = false
        hostedView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        hostedView.backgroundColor = .clear
        scrollView.addSubview(hostedView)

        NSLayoutConstraint.activate([
            hostedView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            hostedView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            hostedView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            hostedView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            hostedView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            hostedView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        ])

        // Ajout du Double Tap pour l'UX
        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)

        return scrollView
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(hostingController: UIHostingController(rootView: content))
    }

    func updateUIView(_ uiView: UIScrollView, context: Context) {
        context.coordinator.hostingController.rootView = content
    }

    class Coordinator: NSObject, UIScrollViewDelegate {
        var hostingController: UIHostingController<Content>

        init(hostingController: UIHostingController<Content>) {
            self.hostingController = hostingController
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            return hostingController.view
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView = gesture.view as? UIScrollView else { return }
            if scrollView.zoomScale > 1 {
                scrollView.setZoomScale(1, animated: true)
            } else {
                scrollView.setZoomScale(3, animated: true)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ImageDetailView(journal: .preview1)
    }
}
