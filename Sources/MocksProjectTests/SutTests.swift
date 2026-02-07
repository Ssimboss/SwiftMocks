//
//  SutTests.swift
//  MocksProjectTests
//

import Testing
@testable import MocksProject

@Suite("Testing SUT")
struct SutTests {
    var dependency: DependencyMock
    var sut: Sut

    init() {
        dependency = DependencyMock()
        sut = Sut(dependency: dependency)
    }

    @Test("Simple Call")
    func simpleCall() {
        // When
        sut.simpleCall()
        // Then
        #expect(dependency.doSomethingMock.callsCount == 1)
    }

    @Test("Parameterized Call")
    func parameterizedCall() {
        // When
        sut.parameterizedCall()
        // Then
        #expect(dependency.doSomethingWithParameterMock.callsCount == 1)
        #expect(dependency.doSomethingWithParameterMock.parametersHistory.last == "a string")
    }

    @Test("ReturningCall Call")
    func returningCall() {
        dependency.doSomethingWithReturnMock.returningValue = true
        // When
        sut.returningCall()
        // Then
        #expect(dependency.doSomethingWithReturnMock.callsCount == 1)
        #expect(dependency.doSomethingWithReturnMock.parametersHistory.last == "str")
    }

    @Test("Property Read")
    func propertyRead() {
        dependency.somePropertyGetMock.returningValue = 7
        // When
        sut.propertyRead()
        // Then
        #expect(dependency.somePropertyGetMock.callsCount == 1)
    }

    @Test("Property write")
    func propertyWrite() {
        // When
        sut.propertyWrite()
        // Then
        #expect(dependency.somePropertySetMock.callsCount == 1)
        #expect(dependency.somePropertySetMock.parametersHistory.last == 67)
    }

    @Test("Multi-Parameterized Call")
    func multiParameterizedCall() {
        dependency.doSomethingWithMultiParametersMock.returningValue = false
        // When
        sut.multiParameterizedCall()
        // Then
        #expect(dependency.doSomethingWithMultiParametersMock.callsCount == 1)
        #expect(dependency.doSomethingWithMultiParametersMock.parametersHistory.last?.0 == "another string")
        #expect(dependency.doSomethingWithMultiParametersMock.parametersHistory.last?.1 == 42)
    }

    @Test("Throwing Call")
    func throwingCall() {
        dependency.doSomethingWithThrowingMock.returningValue = .failure(.typicalError)
        // When
        sut.throwingCall()
        // Then
        #expect(dependency.doSomethingWithThrowingMock.callsCount == 1)
        #expect(dependency.doSomethingWithThrowingMock.parametersHistory.last?.0 == "StRiNg")
        #expect(dependency.doSomethingWithThrowingMock.parametersHistory.last?.1 == 23)
    }

    @Test("Async Call")
    func asyncCall() async throws {
        dependency.doSomethingWithAsyncMock.returningValue = .failure(.typicalError)
        // When
        sut.asyncCall()
        // Then
        try await dependency.doSomethingWithAsyncMock.await(callsCount: 1)
        #expect(dependency.doSomethingWithAsyncMock.callsCount == 1)
        #expect(dependency.doSomethingWithAsyncMock.parametersHistory.last?.0 == "s_t_r_i_n_g")
        #expect(dependency.doSomethingWithAsyncMock.parametersHistory.last?.1 == 228)
    }
}
