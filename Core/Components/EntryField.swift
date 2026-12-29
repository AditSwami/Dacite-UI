//
//  EntryField.swift
//  Dacite-UI
//
//  A one-line text field that keeps the keyboard up when Return is tapped, for typing several things in a row.
//  SwiftUI's TextField closes and reopens it, which loses the letters typed in between.
//

import SwiftUI

struct EntryField: UIViewRepresentable {
    let placeholder: String
    @Binding var text: String
    @Binding var isFocused: Bool
    let onReturn: () -> Void

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.attributedPlaceholder = NSAttributedString(string: placeholder,
                                                         attributes: [.foregroundColor: UIColor(Theme.textTertiary)])
        field.textColor = UIColor(Theme.textPrimary)
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.returnKeyType = .done
        // A long title scrolls inside the field instead of widening it.
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.setContentHuggingPriority(.required, for: .vertical)
        field.addAction(UIAction { [weak field, coordinator = context.coordinator] _ in
            coordinator.parent.text = field?.text ?? ""
        }, for: .editingChanged)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.parent = self
        if field.text != text { field.text = text }
        if isFocused && !field.isFirstResponder && field.window != nil { field.becomeFirstResponder() }
        if !isFocused && field.isFirstResponder { field.resignFirstResponder() }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    /// Passes on what happens in the field.
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: EntryField

        init(parent: EntryField) { self.parent = parent }

        func textFieldDidBeginEditing(_ field: UITextField) { parent.isFocused = true }

        func textFieldDidEndEditing(_ field: UITextField) {
            if parent.isFocused { parent.isFocused = false }
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            parent.onReturn()
            field.text = parent.text   // right away, so the next letter starts a new text
            return false
        }
    }
}
