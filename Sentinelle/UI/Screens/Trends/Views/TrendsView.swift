import SwiftUI
import SwiftData

struct TrendsView: View {
    @Environment(AppDependencies.self) private var dependencies
    @Query(sort: \Journal.date, order: .reverse) private var journals: [Journal]
    @State private var viewModel: TrendsViewModel?

    var body: some View {
        ZStack {
            SunsetGradientView().ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    if let viewModel {
                        TrendPeriodPicker(selection: Binding(
                            get: { viewModel.selectedPeriod },
                            set: { newValue in
                                viewModel.selectedPeriod = newValue
                                Task { await viewModel.refresh(journals: journals) }
                            }
                        ))
                        content(for: viewModel)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .navigationTitle("Tendances")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if viewModel == nil {
                viewModel = TrendsViewModel(assistantService: dependencies.wellbeingAssistantService)
            }
            await viewModel?.refresh(journals: journals)
        }
        .onChange(of: journals.count) { _, _ in
            Task { await viewModel?.refresh(journals: journals) }
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("Votre voyage intérieur")
                .font(.system(.title2, design: .serif, weight: .bold))
            Text("Une lecture douce de votre période")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .padding(.top, 4)
    }

    @ViewBuilder
    private func content(for viewModel: TrendsViewModel) -> some View {
        if let emptyState = viewModel.emptyState {
            TrendsEmptyStateView(state: emptyState)
        } else {
            ForEach(viewModel.visibleSections) { section in
                sectionView(for: section)
            }
        }
    }

    @ViewBuilder
    private func sectionView(for section: TrendSection) -> some View {
        switch section {
        case .summary(let summary, let subtitle):
            TrendSummaryCard(summary: summary, subtitle: subtitle)
        case .emotionalChart(let points, let period):
            EmotionalChartView(dataPoints: points, period: period)
        case .writingFrequency(let stats, let period):
            WritingFrequencyCard(stats: stats, period: period)
        case .dominantMoods(let moods):
            DominantMoodsView(moods: moods)
        case .recurringThemes(let themes):
            RecurringThemesView(themes: themes)
        case .moodTagCorrelations(let correlations):
            MoodTagCorrelationView(correlations: correlations)
        case .reflectionSuggestions(let suggestions):
            ReflectionSuggestionsCard(suggestions: suggestions)
        case .assistantAdvice(let advices):
            AssistantAdviceCard(advices: advices)
        }
    }
}

#Preview {
    NavigationStack {
        TrendsView()
    }
    .modelContainer(for: Journal.self, inMemory: true)
    .environment(AppDependencies())
}
