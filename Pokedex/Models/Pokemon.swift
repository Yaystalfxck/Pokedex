//
//  Pokemon.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//
import Foundation


struct PokemonListResponse: Codable {
    let results: [Pokemon]
}


struct Pokemon: Codable {
    var name: String
    var url: String
    
    var id: Int {
        let components = url.split(separator: "/")
        return Int(components.last ?? "0") ?? 0
    }
    
    var imageURL: String {
        "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png"
    }
    var capitalizedName: String {
            name.prefix(1).uppercased() + name.dropFirst()
        }
}
