//
//  APIService.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//

import Foundation


enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError
}

class APIService {
    static let shared = APIService()
    private init() {}
    
    private let baseURL = "https://pokeapi.co/api/v2"
    
    
    
    func fetchPokemonList(limit: Int = 151, completion: @escaping (Result <[Pokemon], NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/pokemon?limit=\(limit)") else {
            return
        }
        URLSession.shared.dataTask(with: url) {data, _, error in
            guard let data = data, error == nil else {
                completion(.failure(.noData))
                return
            }
            do {
                let response = try JSONDecoder().decode(PokemonListResponse.self, from: data)
                completion(.success(response.results))
            } catch {
                completion(.failure(.decodingError))
            }
            
        } .resume()
    }
    
    
    
    func fetchPokemonDetail( id: Int, completion: @escaping (Result <PokemonDetail, NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/pokemon/\(id)") else {
            return
        }
        URLSession.shared.dataTask(with: url) {data, _, error in
            guard let data = data, error == nil else {
                completion(.failure(.noData))
                return
            }
            do {
                let detail = try JSONDecoder().decode(PokemonDetail.self, from: data)
                completion(.success(detail))
            } catch {
                completion(.failure(.decodingError))
            }
            
        } .resume()
    }
    
    
    func fetchImage(from urlString: String, completion: @escaping (Result<Data, NetworkError>) -> Void) {
            guard let url = URL(string: urlString) else {
                completion(.failure(.invalidURL))
                return
            }
            
            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data else {
                    completion(.failure(.noData))
                    return
                }
                completion(.success(data))
            }.resume()
        }
    
    
    
    
}
