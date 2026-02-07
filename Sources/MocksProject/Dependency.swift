//
//  Dependency.swift
//  MocksProject
//

protocol DependencyProtocol: Sendable {
    // Simple call
    func doSomething()
    // Parameterized call
    func doSomething(parameter: String)
    // Returning call
    func doSomething(string: String) -> Bool
    // Property
    var someProperty: Int { get set }
    // Multi-parameterized call
    func doSomething(string: String, number: Int) -> Bool
    // Throwing call
    func doSomethingThrowing(string: String, number: Int) throws(SomeError) -> Bool
    // Async call
    func doSomethingAsync(string: String, number: Int) async throws(SomeError) -> Bool
}

enum SomeError: Error {
    case typicalError
}
