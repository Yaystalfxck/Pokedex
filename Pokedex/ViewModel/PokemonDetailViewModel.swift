//
//  PokemonDetailViewModel.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//

import Foundation


class PokemonDetailViewModel {
    private(set) var detail: PokemonDetail?
    var onDataLoaded: (() -> Void)?
    var onError: ((String) -> Void)?
    
    func loadDetail(id: Int) {
        APIService.shared.fetchPokemonDetail(id: id) { [weak self] result in
            
            DispatchQueue.main.async {
                switch result {
                case .success(let detail):
                    self?.detail = detail
                    self?.onDataLoaded?()
                case .failure:
                    self?.onError?("Не удалось загрузить данные")
                }
            }
            
        }
    }
    
}
