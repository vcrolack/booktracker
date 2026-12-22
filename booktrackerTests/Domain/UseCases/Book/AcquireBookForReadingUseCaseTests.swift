//
//  AcquireBookForReadingUseCaseTests.swift
//  booktracker
//
//  Created by Victor rolack on 21-12-26.
//

import Foundation
import Testing
@testable import booktracker

@Suite("AcquireBookForReadingUseCase")
struct AcquireBookForReadingUseCaseTests {
    let bookId = UUID()
    
    @Test("Update ownership correctly", arguments: [Ownership.owner, Ownership.borrowed])
    func updateOwnershipCorrectly(newOwnership: Ownership) async throws {
        let book = try Book.fixture(id: bookId, ownership: .notOwner)
        let repository = MockBookRepository(books: [book])
        let sut = AcquireBookForReadingUseCase(repository: repository)
        
        try await sut.execute(bookId: bookId, newOwnership: newOwnership)
        
        let savedBooks = await repository.savedBooks
        #expect(savedBooks.count == 1)
        
        let savedBook = try #require(savedBooks.first)
        #expect(savedBook.id == bookId)
        #expect(savedBook.ownership == newOwnership)
    }
    
    @Test("Cannot update because book not found")
    func cannotUpdateCauseNotFound() async throws {
        let repository = MockBookRepository(books: [])
        let sut = AcquireBookForReadingUseCase(repository: repository)
        
        await #expect(throws: RepositoryError.notFound) {
            try await sut.execute(bookId: bookId, newOwnership: .owner)
        }
    }
    
    @Test("save failed and propagate error")
    func saveFailedAndPropagateError() async throws {
        let book = try Book.fixture(id: bookId, ownership: .notOwner)
    }
}

