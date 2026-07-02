//
//  LoginViewController.swift
//  Pokedex
//
//  Created by Sergey on 02.07.2026.
//

import UIKit

class LoginViewModel {

    var onSuccess: (() -> Void)?
    var onError: ((String) -> Void)?
    
    func login(email: String?, password: String?) {
        guard let email = email, !email.isEmpty,
              let password = password, !password.isEmpty else {
            onError?("Заполните все поля")
            return
        }
        guard email.contains("@") else {
            onError?("Не корректный email")
            return
        }
        guard password.count >= 6 else {
            onError?("Пароль должен быть не менее 6 символов")
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.onSuccess?()
            
        }
        
    }

}

