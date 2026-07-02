//
//  PokemonListViewModel.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//

import Foundation


class PokemonListViewModel {
    private(set) var pokemons: [Pokemon] = []
    private(set) var filteredPokemons: [Pokemon] = []
    var isSeraching = false
    
    var onDataLoaded: (() -> Void)?
    var onError: ((String) -> Void)?
    
    
    func loadPokemons() {
        APIService.shared.fetchPokemonList { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let pokemons):
                    self?.pokemons = pokemons
                    self?.filteredPokemons = pokemons
                    self?.onDataLoaded?()
                case .failure:
                    self?.onError?("Не удалось загрузить покемонов")
                }
            }
        }
    }
    
    func search(query: String) {
        if query.isEmpty {
            isSeraching = false
            filteredPokemons = pokemons
        } else {
            isSeraching = true
            filteredPokemons = pokemons.filter({
                $0.name.lowercased().contains(query.lowercased())
            })
            onDataLoaded?()
        }
    }
    
    var count: Int {filteredPokemons.count}
    
    func pokemon(at index: Int) -> Pokemon {
        filteredPokemons[index]
    }
    
}
