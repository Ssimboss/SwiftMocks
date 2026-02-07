//
//  DependencyMock.swift
//  MocksProject
//
//  Created by Andrei Simvolokov on 07/02/2026.
//

import Foundation
@testable import MocksProject

final class DependencyMock: DependencyProtocol, @unchecked Sendable {
    struct DoSomethingMock {
        var callsCount: Int = 0
    }
    var doSomethingMock = DoSomethingMock()
    func doSomething() {
        doSomethingMock.callsCount += 1
    }

    struct DoSomethingWithParameterMock {
        var parametersHistory: [String] = []
        var callsCount: Int { parametersHistory.count }
    }
    var doSomethingWithParameterMock = DoSomethingWithParameterMock()
    func doSomething(parameter: String) {
        doSomethingWithParameterMock
            .parametersHistory
            .append(parameter)
    }

    struct DoSomethingWithReturnMock {
        var returningValue: Bool?
        var parametersHistory: [String] = []
        var callsCount: Int { parametersHistory.count }
    }
    var doSomethingWithReturnMock = DoSomethingWithReturnMock()
    func doSomething(string: String) -> Bool {
        doSomethingWithReturnMock
            .parametersHistory
            .append(string)
        return doSomethingWithReturnMock.returningValue!
    }

    struct SomePropertyGetMock {
        var returningValue: Int?
        var parametersHistory: [Void] = []
        var callsCount: Int { parametersHistory.count }
    }
    struct SomePropertySetMock {
        var parametersHistory: [Int] = []
        var callsCount: Int { parametersHistory.count }
    }
    var somePropertyGetMock = SomePropertyGetMock()
    var somePropertySetMock = SomePropertySetMock()
    var someProperty: Int {
        get {
            somePropertyGetMock.parametersHistory.append(())
            return somePropertyGetMock.returningValue!
        }
        set {
            somePropertySetMock.parametersHistory.append(newValue)
        }
    }

    struct DoSomethingWithMultiParametersMock {
        var returningValue: Bool?
        var parametersHistory: [(String, Int)] = []
        var callsCount: Int { parametersHistory.count }
    }
    var doSomethingWithMultiParametersMock = DoSomethingWithMultiParametersMock()
    func doSomething(string: String, number: Int) -> Bool {
        doSomethingWithMultiParametersMock
            .parametersHistory
            .append((string, number))
        return doSomethingWithMultiParametersMock.returningValue!
    }

    struct DoSomethingWithThrowingMock {
        var returningValue: Result<Bool, SomeError>?
        var parametersHistory: [(String, Int)] = []
        var callsCount: Int { parametersHistory.count }
    }
    var doSomethingWithThrowingMock = DoSomethingWithThrowingMock()
    func doSomethingThrowing(string: String, number: Int) throws(SomeError) -> Bool {
        doSomethingWithThrowingMock
            .parametersHistory
            .append((string, number))
        switch doSomethingWithThrowingMock.returningValue! {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }

    struct DoSomethingWithAsyncMock {
        var returningValue: Result<Bool, SomeError>?
        var parametersHistory: [(String, Int)] = []
        var callsCount: Int { parametersHistory.count }
        private let awaitMock = AwaitMock()
        func await(callsCount: Int) async throws {
            guard self.callsCount < callsCount else {
                return
            }
            try await awaitMock.await(callsCount: callsCount)
        }
        fileprivate func resume() async {
            await awaitMock.resume(callsCount: callsCount)
        }
    }
    var doSomethingWithAsyncMock = DoSomethingWithAsyncMock()
    func doSomethingAsync(string: String, number: Int) async throws(SomeError) -> Bool {
        doSomethingWithAsyncMock
            .parametersHistory
            .append((string, number))
        await doSomethingWithAsyncMock.resume()
        switch doSomethingWithAsyncMock.returningValue! {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
}

enum AwaitError: Error {
    case timeout
}

actor AwaitMock {
    private var continuations: [Int : [UUID : CheckedContinuation<Void, Error>]] = [:]
    
    func await(callsCount: Int) async throws {
        try await withCheckedThrowingContinuation { continuation in
            var countContinuations = continuations[callsCount] ?? [:]
            let identifier = UUID()
            countContinuations[identifier] = continuation
            continuations[callsCount] = countContinuations
            Task {
                try await Task.sleep(for: .milliseconds(100))
                guard var countContinuations = continuations[callsCount],
                      let continuation = countContinuations[identifier] else {
                    return
                }
                countContinuations[identifier] = nil
                continuations[callsCount] = countContinuations
                continuation.resume(throwing: AwaitError.timeout)
            }
        }
    }
    
    func resume(callsCount: Int) {
        continuations[callsCount]?.forEach { _, continuation in
            continuation.resume()
        }
    }
}
