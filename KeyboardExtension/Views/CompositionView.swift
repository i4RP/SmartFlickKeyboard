import UIKit

final class CompositionView: UIView {

    var onTextChanged: ((String) -> Void)?
    var onSubmit: (() -> Void)?

    var currentText: String {
        return textField.text ?? ""
    }

    private let textField: UITextField = {
        let field = UITextField()
        field.placeholder = "Type English here..."
        field.font = .systemFont(ofSize: 15)
        field.borderStyle = .none
        field.backgroundColor = .clear
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.spellCheckingType = .no
        field.returnKeyType = .done
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let clearButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        button.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: config), for: .normal)
        button.tintColor = .systemGray3
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isHidden = true
        return button
    }()

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(white: 0.2, alpha: 1.0)
                : .white
        }
        view.layer.cornerRadius = 8
        view.layer.borderWidth = 0.5
        view.layer.borderColor = UIColor.systemGray4.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayout()
    }

    private func setupLayout() {
        backgroundColor = UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(white: 0.12, alpha: 1.0)
                : UIColor(white: 0.95, alpha: 1.0)
        }

        addSubview(containerView)
        containerView.addSubview(textField)
        containerView.addSubview(clearButton)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 44),

            containerView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),

            textField.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 4),
            textField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            textField.trailingAnchor.constraint(equalTo: clearButton.leadingAnchor, constant: -4),
            textField.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -4),

            clearButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -8),
            clearButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            clearButton.widthAnchor.constraint(equalToConstant: 24),
            clearButton.heightAnchor.constraint(equalToConstant: 24),
        ])

        textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        textField.delegate = self
        clearButton.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)
    }

    func insertText(_ text: String) {
        if let selectedRange = textField.selectedTextRange {
            textField.replace(selectedRange, withText: text)
        } else {
            textField.text = (textField.text ?? "") + text
        }
        textFieldDidChange(textField)
    }

    func deleteBackward() {
        guard let text = textField.text, !text.isEmpty else { return }
        if let selectedRange = textField.selectedTextRange,
           let start = textField.position(from: selectedRange.start, offset: -1) {
            let range = textField.textRange(from: start, to: selectedRange.start)
            if let range = range {
                textField.replace(range, withText: "")
            }
        } else {
            textField.text = String(text.dropLast())
        }
        textFieldDidChange(textField)
    }

    func clear() {
        textField.text = ""
        clearButton.isHidden = true
        onTextChanged?("")
    }

    @objc private func textFieldDidChange(_ sender: UITextField) {
        let text = sender.text ?? ""
        clearButton.isHidden = text.isEmpty
        onTextChanged?(text)
    }

    @objc private func clearTapped() {
        clear()
    }
}

extension CompositionView: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        onSubmit?()
        return false
    }
}
