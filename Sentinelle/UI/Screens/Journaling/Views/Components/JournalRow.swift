//
//  JournalRow.swift
//  Sentinelle
//
//  Created by Sebby on 02/11/2024.
//

import SwiftUI

struct JournalRow: View {
    var journal: Journal
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.colorScheme) private var colorScheme
    @State private var isExpanded: Bool = false
    let onEdit: () -> Void
    let onDelete: (Journal) -> Void

    var body: some View {
        let moments = journal.moments
        let media = journal.mediaPhotos
        let carouselMoments = moments.filter { $0.kind != .song }
        let hasCarousel = !media.isEmpty || !carouselMoments.isEmpty
        VStack(spacing: 0) {
            if hasCarousel {
                JournalPhotoCarousel(photos: media, moments: carouselMoments)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(8)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(journal.title)
                        .font(.system(.headline, design: .serif))
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Text(Mood.getMood(journal.dailyMood).icon)
                        .font(.title3)
                }

                Text(journal.text)
                    .font(.system(.subheadline, design: .serif))
                    .lineLimit(isExpanded ? nil : 3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)

                if isExpanded {
                    JournalMomentsView(moments: moments)
                } else if !moments.isEmpty {
                    Label("Moments ajoutés : \(moments.count)", systemImage: "sparkles")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text(journal.date, style: .date)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.tertiary)
                    
                    Spacer()
                    
                    Menu {
                        Button("Modifier", systemImage: "pencil") { onEdit() }
                        Button("Supprimer", systemImage: "trash", role: .destructive) {
                            deleteAction()
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.body)
                            .fontWeight(.bold)
                            .foregroundStyle(dependencies.appearanceManager.currentAccentColor)
                            .padding(8)
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }
            .padding(.top, hasCarousel ? 0 : 16)
            .padding([.horizontal, .bottom], 16)
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(colorScheme == .dark ? 0.1 : 0.5), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }

    private func deleteAction() {
        withAnimation {
            onDelete(journal)
        }
    }
}

#Preview {
    NavigationStack {
        ZStack {
            SunsetGradientView()
            JournalRow(journal: .preview1, onEdit: {}, onDelete: { _ in })
                .frame(maxHeight: 400)
                .padding()
            
        }
    }
    .environment(AppDependencies())
}
