//
//  Sut.swift
//  MocksProject
//
//  Created by Andrei Simvolokov on 07/02/2026.
//

typealias Sut = SystemUnderTest

final class SystemUnderTest {
    private var dependency: DependencyProtocol
    
    init(dependency: DependencyProtocol) {
        self.dependency = dependency
    }

    func simpleCall() {
        dependency.doSomething()
    }

    func parameterizedCall() {
        dependency.doSomething(parameter: "a string")
    }

    func returningCall() {
        _ = dependency.doSomething(string: "str")
    }

    func propertyRead() {
        _ = dependency.someProperty
    }

    func propertyWrite() {
        dependency.someProperty = 67
    }

    func multiParameterizedCall() {
        _ = dependency.doSomething(
            string: "another string",
            number: 42
        )
    }

    func throwingCall() {
        _ = try? dependency.doSomethingThrowing(
            string: "StRiNg",
            number: 23
        )
    }

    func asyncCall() {
        Task { [dependency] in
            _ = try? await dependency.doSomethingAsync(
                string: "s_t_r_i_n_g",
                number: 228
            )
        }
    }
}
