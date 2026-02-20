import UIKit

final class SuggestionView: UIView {

    var onSuggestionTapped: ((String) -> Void)?

    private var correctedText: String = ""

    private let suggestionButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = .systemFont(ofSize: 15)
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.lineBreakMode = .byTruncatingTail
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.isHidden = true
        return button
    }()

    private let iconView: UIImageView = {
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        let image = UIImage(systemName: "text.badge.checkmark", withConfiguration: config)
        let iv = UIImageView(image: image)
        iv.tintColor = .systemBlue
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.isHidden = true
        return iv
    }()

    private let separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray4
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
                ? UIColor(white: 0.15, alpha: 1.0)
                : UIColor(white: 0.97, alpha: 1.0)
        }

        addSubview(iconView)
        addSubview(suggestionButton)
        addSubview(separatorLine)

        let heightConst = heightAnchor.constraint(equalToConstant: 0)
        heightConst.priority = .defaultHigh

        NSLayoutConstraint.activate([
            heightConst,

            iconView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),

            suggestionButton.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 4),
            suggestionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            suggestionButton.topAnchor.constraint(equalTo: topAnchor),
            suggestionButton.bottomAnchor.constraint(equalTo: bottomAnchor),

            separatorLine.leadingAnchor.constraint(equalTo: leadingAnchor),
            separatorLine.trailingAnchor.constraint(equalTo: trailingAnchor),
            separatorLine.bottomAnchor.constraint(equalTo: bottomAnchor),
            separatorLine.heightAnchor.constraint(equalToConstant: 0.5),
        ])

        suggestionButton.addTarget(self, action: #selector(suggestionTapped), for: .touchUpInside)
    }

    func showSuggestion(original: String, corrected: String) {
        correctedText = corrected

        let attributed = NSMutableAttributedString()

        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .medium),
            .foregroundColor: UIColor.systemGray
        ]
        attributed.append(NSAttributedString(string: "修正候補: ", attributes: labelAttrs))

        let correctedAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 15, weight: .medium),
            .foregroundColor: UIColor.label
        ]
        attributed.append(NSAttributedString(string: corrected, attributes: correctedAttrs))

        suggestionButton.setAttributedTitle(attributed, for: .normal)
        suggestionButton.isHidden = false
        iconView.isHidden = false

        updateHeight(44)
    }

    func clearSuggestions() {
        suggestionButton.isHidden = true
        iconView.isHidden = true
        correctedText = ""
        updateHeight(0)
    }

    private func updateHeight(_ height: CGFloat) {
        for constraint in constraints where constraint.firstAttribute == .height {
            constraint.constant = height
        }

        UIView.animate(withDuration: 0.2) {
            self.superview?.layoutIfNeeded()
        }
    }

    @objc private func suggestionTapped() {
        guard !correctedText.isEmpty else { return }

        UIView.animate(withDuration: 0.1, animations: {
            self.suggestionButton.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.suggestionButton.transform = .identity
            }
        }

        onSuggestionTapped?(correctedText)
    }
}
