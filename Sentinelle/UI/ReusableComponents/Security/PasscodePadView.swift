//
//  PasscodePadView.swift
//  Sentinelle
//
//  Created by Sébastien DAGUIN on 20/03/2026.
//

import SwiftUI

struct PasscodePadView: View {
    let passcodeLength: Int
    let enteredDigits: Int
    let onDigit: (Int) -> Void
    let onDelete: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 18), count: 3)
    private let keypadRows: [[PasscodeKey]] = [
        [.digit(1), .digit(2), .digit(3)],
        [.digit(4), .digit(5), .digit(6)],
        [.digit(7), .digit(8), .digit(9)],
        [.empty, .digit(0), .delete]
    ]

    var body: some View {
        VStack(spacing: 24) {
            HStack(spacing: 16) {
                ForEach(0..<passcodeLength, id: \.self) { index in
                    Circle()
                        .fill(index < enteredDigits ? .white : .white.opacity(0.22))
                        .frame(width: 14, height: 14)
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(0.25), lineWidth: 1)
                        }
                }
            }

            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(keypadRows.flatMap(\.self), id: \.id) { key in
                    switch key {
                    case .digit(let value):
                        Button {
                            onDigit(value)
                        } label: {
                            Text("\(value)")
                                .font(.system(size: 28, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(width: 78, height: 78)
                                .background(.white.opacity(0.12))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    case .delete:
                        Button {
                            onDelete()
                        } label: {
                            Image(systemName: "delete.left.fill")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .frame(width: 78, height: 78)
                                .background(.white.opacity(0.12))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    case .empty:
                        Color.clear
                            .frame(width: 78, height: 78)
                    }
                }
            }
        }
    }
}

private enum PasscodeKey: Hashable {
    case digit(Int)
    case delete
    case empty

    var id: String {
        switch self {
        case .digit(let value):
            return "digit-\(value)"
        case .delete:
            return "delete"
        case .empty:
            return "empty"
        }
    }
}
