import SwiftUI
import Charts

struct EmotionalChartView: View {
    let dataPoints: [EmotionalDataPoint]
    let period: TrendsPeriod

    private var pointsWithEntries: [EmotionalDataPoint] {
        dataPoints.filter { $0.hasEntry }
    }

    var body: some View {
        TrendCardContainer(
            title: "Évolution émotionnelle",
            subtitle: "Aperçu doux de votre ressenti sur \(period.longLabel)"
        ) {
            if pointsWithEntries.count < 2 {
                emptyState
            } else {
                chart
            }
        }
    }

    private var chart: some View {
        Chart {
            ForEach(pointsWithEntries) { point in
                AreaMark(
                    x: .value("Jour", point.date),
                    y: .value("Bien-être", point.averageScore)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.35), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Jour", point.date),
                    y: .value("Bien-être", point.averageScore)
                )
                .interpolationMethod(.catmullRom)
                .lineStyle(StrokeStyle(lineWidth: 2.5))
                .foregroundStyle(.blue)

                PointMark(
                    x: .value("Jour", point.date),
                    y: .value("Bien-être", point.averageScore)
                )
                .symbolSize(20)
                .foregroundStyle(.blue)
            }
        }
        .chartYScale(domain: 0...1)
        .chartYAxis {
            AxisMarks(values: [0, 0.5, 1]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let raw = value.as(Double.self) {
                        Text(yAxisLabel(for: raw))
                            .font(.caption2)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: xStride)) { value in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    .font(.caption2)
            }
        }
        .frame(height: 200)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("Pas encore assez de jours différents pour tracer une évolution.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 140)
    }

    private var xStride: Int {
        switch period {
        case .thirtyDays: return 5
        case .ninetyDays: return 14
        }
    }

    private func yAxisLabel(for value: Double) -> String {
        switch value {
        case 1.0: return "Élevé"
        case 0.5: return "Neutre"
        case 0.0: return "Bas"
        default:  return ""
        }
    }
}
