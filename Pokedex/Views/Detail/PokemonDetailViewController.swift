//
//  PokemonDetailViewController.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//

import UIKit

class PokemonDetailViewController: UIViewController {
    
    private let viewModel = PokemonDetailViewModel()
    private let pokemonID: Int
    private let pokemonName: String
    
    init(pokemonID: Int, pokemonName: String) {
        self.pokemonID = pokemonID
        self.pokemonName = pokemonName
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Elements
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let pokemonImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let typeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let infoStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let spinner: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = pokemonName
        view.backgroundColor = .systemBackground
        
        setupLayout()
        bindViewModel()
        
        spinner.startAnimating()
        viewModel.loadDetail(id: pokemonID)
    }
    
    // MARK: - Setup
    
    private func setupLayout() {
        view.addSubview(scrollView)
        view.addSubview(spinner)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(pokemonImageView)
        contentView.addSubview(typeLabel)
        contentView.addSubview(infoStackView)
        contentView.addSubview(statsStackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            pokemonImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            pokemonImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            pokemonImageView.widthAnchor.constraint(equalToConstant: 200),
            pokemonImageView.heightAnchor.constraint(equalToConstant: 200),
            
            typeLabel.topAnchor.constraint(equalTo: pokemonImageView.bottomAnchor, constant: 12),
            typeLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            infoStackView.topAnchor.constraint(equalTo: typeLabel.bottomAnchor, constant: 24),
            infoStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            infoStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),
            
            statsStackView.topAnchor.constraint(equalTo: infoStackView.bottomAnchor, constant: 24),
            statsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            statsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            statsStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32),
            
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.onDataLoaded = { [weak self] in
            guard let self = self, let detail = self.viewModel.detail else { return }
            self.spinner.stopAnimating()
            self.populateUI(with: detail)
        }
        
        viewModel.onError = { [weak self] message in
            self?.spinner.stopAnimating()
            let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self?.present(alert, animated: true)
        }
    }
    
    private func populateUI(with detail: PokemonDetail) {
        typeLabel.text = "Тип: \(detail.typeNames)"
        
        // Блоки роста/веса
        let heightBlock = makeInfoBlock(title: "Рост", value: detail.heightInMeters)
        let weightBlock = makeInfoBlock(title: "Вес", value: detail.weightInMeters)
        infoStackView.addArrangedSubview(heightBlock)
        infoStackView.addArrangedSubview(weightBlock)
        
        // Статы
        for stat in detail.stats {
            let statView = makeStatRow(name: stat.stat.name.capitalized, value: stat.baseStat)
            statsStackView.addArrangedSubview(statView)
        }
        
        // Картинка
        let imageURL = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(detail.id).png"
        URLSession.shared.dataTask(with: URL(string: imageURL)!) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.pokemonImageView.image = image
            }
        }.resume()
    }
    
    // Блок с заголовком и значением (рост/вес)
    private func makeInfoBlock(title: String, value: String) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 12
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        valueLabel.textAlignment = .center
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let stack = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])
        return container
    }
    
    // Строка стата (HP, Attack и т.д.)
    private func makeStatRow(name: String, value: Int) -> UIView {
        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.font = .systemFont(ofSize: 14)
        nameLabel.textColor = .secondaryLabel
        nameLabel.widthAnchor.constraint(equalToConstant: 100).isActive = true
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let progress = UIProgressView()
        progress.progressTintColor = value > 60 ? .systemGreen : .systemOrange
        progress.setProgress(Float(value) / 150.0, animated: false)
        progress.translatesAutoresizingMaskIntoConstraints = false
        
        let valueLabel = UILabel()
        valueLabel.text = "\(value)"
        valueLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        valueLabel.textAlignment = .right
        valueLabel.widthAnchor.constraint(equalToConstant: 36).isActive = true
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let row = UIStackView(arrangedSubviews: [nameLabel, progress, valueLabel])
        row.axis = .horizontal
        row.spacing = 8
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        return row
    }
}
