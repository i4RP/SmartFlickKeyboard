import UIKit

enum KeyType {
    case character(String)
    case space
    case backspace
    case shift
    case enter
    case switchKeyboard
    case dismiss
}

final class KeyboardLayoutView: UIView {

    var onKeyTapped: ((KeyType) -> Void)?

    private var shiftButton: UIButton?
    private var isShifted = false
    private var isCapsLock = false

    private let rows: [[KeyDefinition]] = [
        [.char("q"), .char("w"), .char("e"), .char("r"), .char("t"),
         .char("y"), .char("u"), .char("i"), .char("o"), .char("p")],
        [.char("a"), .char("s"), .char("d"), .char("f"), .char("g"),
         .char("h"), .char("j"), .char("k"), .char("l")],
        [.shift, .char("z"), .char("x"), .char("c"), .char("v"),
         .char("b"), .char("n"), .char("m"), .backspace],
        [.switchKeyboard, .space, .enter]
    ]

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
                : UIColor(red: 0.82, green: 0.84, blue: 0.86, alpha: 1.0)
        }

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 6
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
        ])

        for (index, row) in rows.enumerated() {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = index == 3 ? 6 : 4
            rowStack.distribution = index == 3 ? .fill : .fillEqually

            for keyDef in row {
                let button = createButton(for: keyDef, rowIndex: index)
                rowStack.addArrangedSubview(button)
            }

            stackView.addArrangedSubview(rowStack)
        }
    }

    private func createButton(for keyDef: KeyDefinition, rowIndex: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 5
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 1)
        button.layer.shadowOpacity = 0.2
        button.layer.shadowRadius = 0.5
        button.translatesAutoresizingMaskIntoConstraints = false

        let isDark = traitCollection.userInterfaceStyle == .dark

        switch keyDef {
        case .char(let c):
            button.setTitle(c, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 22, weight: .regular)
            button.setTitleColor(.label, for: .normal)
            button.backgroundColor = isDark ? UIColor(white: 0.35, alpha: 1.0) : .white
            button.tag = c.unicodeScalars.first.map { Int($0.value) } ?? 0
            button.addTarget(self, action: #selector(charKeyTapped(_:)), for: .touchUpInside)

        case .space:
            button.setTitle("space", for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 15)
            button.setTitleColor(.label, for: .normal)
            button.backgroundColor = isDark ? UIColor(white: 0.35, alpha: 1.0) : .white
            button.addTarget(self, action: #selector(spaceKeyTapped), for: .touchUpInside)
            if rowIndex == 3 {
                button.setContentHuggingPriority(.defaultLow, for: .horizontal)
                button.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            }

        case .backspace:
            let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            button.setImage(UIImage(systemName: "delete.left", withConfiguration: config), for: .normal)
            button.tintColor = .label
            button.backgroundColor = isDark ? UIColor(white: 0.22, alpha: 1.0) : UIColor(white: 0.72, alpha: 1.0)
            button.addTarget(self, action: #selector(backspaceKeyTapped), for: .touchUpInside)

            let longPress = UILongPressGestureRecognizer(target: self, action: #selector(backspaceLongPress(_:)))
            longPress.minimumPressDuration = 0.3
            button.addGestureRecognizer(longPress)

        case .shift:
            let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            button.setImage(UIImage(systemName: "shift", withConfiguration: config), for: .normal)
            button.tintColor = .label
            button.backgroundColor = isDark ? UIColor(white: 0.22, alpha: 1.0) : UIColor(white: 0.72, alpha: 1.0)
            button.addTarget(self, action: #selector(shiftKeyTapped), for: .touchUpInside)
            shiftButton = button

        case .enter:
            button.setTitle("enter", for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
            button.setTitleColor(.white, for: .normal)
            button.backgroundColor = .systemBlue
            button.addTarget(self, action: #selector(enterKeyTapped), for: .touchUpInside)
            button.widthAnchor.constraint(equalToConstant: 80).isActive = true

        case .switchKeyboard:
            let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
            button.setImage(UIImage(systemName: "globe", withConfiguration: config), for: .normal)
            button.tintColor = .label
            button.backgroundColor = isDark ? UIColor(white: 0.22, alpha: 1.0) : UIColor(white: 0.72, alpha: 1.0)
            button.addTarget(self, action: #selector(switchKeyboardTapped), for: .touchUpInside)
            button.widthAnchor.constraint(equalToConstant: 44).isActive = true
        }

        return button
    }

    func updateShiftState(isShifted: Bool, isCapsLock: Bool) {
        self.isShifted = isShifted
        self.isCapsLock = isCapsLock

        let iconName: String
        if isCapsLock {
            iconName = "capslock.fill"
        } else if isShifted {
            iconName = "shift.fill"
        } else {
            iconName = "shift"
        }

        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        shiftButton?.setImage(UIImage(systemName: iconName, withConfiguration: config), for: .normal)

        updateKeyLabels()
    }

    private func updateKeyLabels() {
        guard let stackView = subviews.first as? UIStackView else { return }
        for case let rowStack as UIStackView in stackView.arrangedSubviews {
            for case let button as UIButton in rowStack.arrangedSubviews {
                if let title = button.title(for: .normal),
                   title.count == 1,
                   title.first?.isLetter == true {
                    let newTitle = (isShifted || isCapsLock) ? title.uppercased() : title.lowercased()
                    button.setTitle(newTitle, for: .normal)
                }
            }
        }
    }

    private var backspaceTimer: Timer?

    @objc private func charKeyTapped(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        onKeyTapped?(.character(title))
        animateKey(sender)
    }

    @objc private func spaceKeyTapped(_ sender: UIButton) {
        onKeyTapped?(.space)
        animateKey(sender)
    }

    @objc private func backspaceKeyTapped(_ sender: UIButton) {
        onKeyTapped?(.backspace)
        animateKey(sender)
    }

    @objc private func backspaceLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                self?.onKeyTapped?(.backspace)
            }
        case .ended, .cancelled:
            backspaceTimer?.invalidate()
            backspaceTimer = nil
        default:
            break
        }
    }

    @objc private func shiftKeyTapped(_ sender: UIButton) {
        onKeyTapped?(.shift)
        animateKey(sender)
    }

    @objc private func enterKeyTapped(_ sender: UIButton) {
        onKeyTapped?(.enter)
        animateKey(sender)
    }

    @objc private func switchKeyboardTapped(_ sender: UIButton) {
        onKeyTapped?(.switchKeyboard)
    }

    private func animateKey(_ button: UIButton) {
        UIView.animate(withDuration: 0.05, animations: {
            button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.05) {
                button.transform = .identity
            }
        }
    }
}

enum KeyDefinition {
    case char(String)
    case space
    case backspace
    case shift
    case enter
    case switchKeyboard
}
