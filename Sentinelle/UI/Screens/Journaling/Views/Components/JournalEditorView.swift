//
//  JournalEditorView.swift
//  Sentinelle
//
//  Created by Sebby on 03/11/2024.
//

import SwiftUI

struct JournalEditorView: View {
    var body: some View {
        NoteEditorView()
    }
}

#Preview {
    JournalEditorView()
        .environment(AppDependencies())
}
