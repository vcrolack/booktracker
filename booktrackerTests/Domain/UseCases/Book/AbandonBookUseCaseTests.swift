//
//  AbandonBookUseCaseTests.swift
//  booktracker
//
//  Created by Victor rolack on 21-12-26.
//

import Foundation
import Testing
@testable import booktracker

@Suite("AbandonBookUseCase")
struct AbandonBookUseCaseTests {
    let bookId = UUID()
    
    @Test("Abandon a book from reading status and save the result")
    func abandonsReadingBookAndSavesIt() async throws {
        let book = try Book.fixture(id: bookId, status: .reading)
        let repository = MockBookRepository(books: [book])
        let sut = AbandonBookUseCase(repository: repository)
        
        try await sut.execute(bookId: bookId, reason: "I didn't like it")
        
        let savedBooks = await repository.savedBooks
        #expect(savedBooks.count == 1)
        
        let savedBook = try #require(savedBooks.first)
        #expect(savedBook.id == bookId)
        #expect(savedBook.status == .abandoned)
        #expect(savedBook.abandonReason == "I didn't like it")
    }
    
    @Test("Book doesn't exist and throw an error")
    func bookDoesntExisteAndThrows() async throws {
        let repository = MockBookRepository(books: [])
        let sut = AbandonBookUseCase(repository: repository)
        
        await #expect(throws: RepositoryError.notFound) {
            try await sut.execute(bookId: bookId)
        }
    }
    
    @Test("Cannot abandon book from another state different of reading")
    func cannotAbandonBookFromInvalidState() async throws {
        let book = try Book.fixture(id: bookId, status: .wishlist)
        let repository = MockBookRepository(books: [book])
        let sut = AbandonBookUseCase(repository: repository)
        
        await #expect(throws: BookDomainError.invalidStateTransition(from: book.status, to: .abandoned)) {
            try await sut.execute(bookId: bookId)
        }
        
        #expect(book.status == .wishlist)
    }
}
