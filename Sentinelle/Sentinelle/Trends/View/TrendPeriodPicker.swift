import SwiftUI

struct TrendPeriodPicker: View {
    @Binding var selection: TrendsPeriod

    var body: some View {
        Picker("Période", selection: $selection) {
            ForEach(TrendsPeriod.allCases) { period in
                Text(period.shortLabel).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Période d'analyse")
    }
}

#Preview {
    @Previewable @State var selection: TrendsPeriod = .thirtyDays
    return TrendPeriodPicker(selection: $selection).padding()
}
