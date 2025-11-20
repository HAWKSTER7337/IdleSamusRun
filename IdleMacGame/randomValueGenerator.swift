//
//  randomValueGenerator.swift
//  IdleMacGame
//
//  Created by Alex Hawkins on 11/18/25.
//

protocol Randomable : Comparable {
    static func random(in range: ClosedRange<Self>) -> Self
}

class randomValueGenerator<Type : Randomable> {
    private var lowerBound : Type
    private var upperBound : Type
    
    init (lowerBound : Type, upperBound : Type) {
        self.lowerBound = lowerBound
        self.upperBound = upperBound
    }
    
    func generate() -> Type {
        return Type.random(in: lowerBound...upperBound)
    }
}
