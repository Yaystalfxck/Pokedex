//
//  PokemonDetails.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//
import Foundation

struct PokemonDetail: Codable {
    let id: Int
    let name: String
    let height: Int
    let weight: Int
    let types: [TypeSlot]
    let stats: [StatSlot]
    
    var capitalizadName: String {
        name.prefix(1).uppercased() + name.dropFirst()
    }
    var heightInMeters: String {
        String(format: "%.1f кг", Double(height) / 10)
    }
    var weightInMeters: String {
        String(format: "%.1f кг", Double(weight) / 10)
    }
    var typeNames: String {
        types.map { $0.type.name.capitalized }.joined(separator: ", ")
    }
}

struct TypeSlot: Codable {
    let type: PokemonType
}
struct PokemonType: Codable {
    let name: String
}

struct StatSlot: Codable {
    let baseStat: Int
    let stat: Stat
    
    enum CodingKeys: String, CodingKey {
            case baseStat = "base_stat"
            case stat
        }
}

struct Stat: Codable {
    let name: String
}
