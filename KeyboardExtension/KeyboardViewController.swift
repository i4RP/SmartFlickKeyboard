import UIKit

final class KeyboardViewController: UIInputViewController {

    private var compositionField: CompositionView!
    private var suggestionBar: SuggestionView!
    private var keyboardLayout: KeyboardLayoutView!
    private var heightConstraint: NSLayoutConstraint?

    private let grammarService = GrammarCorrectionService()
    private var correctionTimer: Timer?
    private let correctionDelay: TimeInterval = 0.8

    private var isShifted = false
    private var isCapsLock = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let desiredHeight: CGFloat = 340
        if heightConstraint == nil {
            heightConstraint = view.heightAnchor.constraint(equalToConstant: desiredHeight)
            heightConstraint?.priority = .defaultHigh
            heightConstraint?.isActive = true
        } else {
            heightConstraint?.constant = desiredHeight
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        updateReturnKeyAppearance()
    }

    private func setupUI() {
        let containerStack = UIStackView()
        containerStack.axis = .vertical
        containerStack.spacing = 0
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerStack)

        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: view.topAnchor),
            containerStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerStack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        suggestionBar = SuggestionView()
        suggestionBar.onSuggestionTapped = { [weak self] correctedText in
            self?.insertCorrectedText(correctedText)
        }
        containerStack.addArrangedSubview(suggestionBar)

        compositionField = CompositionView()
        compositionField.onTextChanged = { [weak self] text in
            self?.scheduleCorrectionCheck(for: text)
        }
        compositionField.onSubmit = { [weak self] in
            self?.submitCompositionText()
        }
        containerStack.addArrangedSubview(compositionField)

        keyboardLayout = KeyboardLayoutView()
        keyboardLayout.onKeyTapped = { [weak self] key in
            self?.handleKeyTap(key)
        }
        containerStack.addArrangedSubview(keyboardLayout)
    }

    private func handleKeyTap(_ key: KeyType) {
        switch key {
        case .character(let char):
            let outputChar: String
            if isShifted || isCapsLock {
                outputChar = char.uppercased()
                if isShifted && !isCapsLock {
                    isShifted = false
                    keyboardLayout.updateShiftState(isShifted: false, isCapsLock: false)
                }
            } else {
                outputChar = char.lowercased()
            }
            compositionField.insertText(outputChar)

        case .space:
            compositionField.insertText(" ")

        case .backspace:
            compositionField.deleteBackward()

        case .shift:
            if isShifted {
                isCapsLock = true
                keyboardLayout.updateShiftState(isShifted: true, isCapsLock: true)
            } else {
                isShifted = true
                isCapsLock = false
                keyboardLayout.updateShiftState(isShifted: true, isCapsLock: false)
            }

        case .enter:
            submitCompositionText()

        case .switchKeyboard:
            advanceToNextInputMode()

        case .dismiss:
            dismissKeyboard()
        }
    }

    private func scheduleCorrectionCheck(for text: String) {
        correctionTimer?.invalidate()
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            suggestionBar.clearSuggestions()
            return
        }

        correctionTimer = Timer.scheduledTimer(withTimeInterval: correctionDelay, repeats: false) { [weak self] _ in
            self?.performCorrection(for: trimmed)
        }
    }

    private func performCorrection(for text: String) {
        grammarService.correct(text: text) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch result {
                case .success(let correction):
                    if correction.correctedText != text {
                        self.suggestionBar.showSuggestion(
                            original: text,
                            corrected: correction.correctedText
                        )
                    } else {
                        self.suggestionBar.clearSuggestions()
                    }
                case .failure:
                    self.suggestionBar.clearSuggestions()
                }
            }
        }
    }

    private func insertCorrectedText(_ text: String) {
        textDocumentProxy.insertText(text)
        compositionField.clear()
        suggestionBar.clearSuggestions()
    }

    private func submitCompositionText() {
        let text = compositionField.currentText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        textDocumentProxy.insertText(text)
        compositionField.clear()
        suggestionBar.clearSuggestions()
    }

    private func updateReturnKeyAppearance() {
        let appearance: UIKeyboardAppearance = traitCollection.userInterfaceStyle == .dark ? .dark : .light
        _ = appearance
    }
}
