import SwiftUI
import UIKit

struct CustomWheelPicker: UIViewRepresentable {
    var models: [String]
    @Binding var selectedModel: String

    func makeUIView(context: Context) -> UIPickerView {
        let pickerView = UIPickerView()
        pickerView.delegate = context.coordinator
        pickerView.dataSource = context.coordinator
        pickerView.backgroundColor = .black // Ensure background is black
        return pickerView
    }

    func updateUIView(_ uiView: UIPickerView, context: Context) {
        context.coordinator.parent = self
        uiView.reloadAllComponents()

        // Set initial selection
        if let index = models.firstIndex(of: selectedModel) {
            uiView.selectRow(index, inComponent: 0, animated: false)
        } else if let firstModel = models.first {
            // If selectedModel is not in models, default to the first model
            DispatchQueue.main.async {
                selectedModel = firstModel
            }
            uiView.selectRow(0, inComponent: 0, animated: false)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
        var parent: CustomWheelPicker

        init(_ pickerView: CustomWheelPicker) {
            self.parent = pickerView
        }

        // MARK: - UIPickerViewDataSource

        func numberOfComponents(in pickerView: UIPickerView) -> Int {
            1
        }

        func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
            parent.models.count
        }

        // MARK: - UIPickerViewDelegate

        func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
            parent.models[row]
        }

        func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
            DispatchQueue.main.async {
                self.parent.selectedModel = self.parent.models[row]
            }
        }

        // Customizing the view for each row to ensure text color
        func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
            var label: UILabel
            if let reusedView = view as? UILabel {
                label = reusedView
            } else {
                label = UILabel()
            }

            label.textColor = .white // Set text color to white
            label.font = UIFont.systemFont(ofSize: 22) // Adjust font size as needed
            label.textAlignment = .center
            label.text = parent.models[row]

            return label
        }
    }
}