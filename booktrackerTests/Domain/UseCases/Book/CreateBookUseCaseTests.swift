//
//  CreateBookUseCaseTests.swift
//  booktracker
//
//  Created by Victor rolack on 22-12-26.
//

import Foundation
import Testing
@testable import booktracker

@Suite("CreateBookUseCase")
struct CreateBookUseCaseTests {
    let bookId = UUID()
    
    @Test("Save the book and returns id")
    func savesBookAndReturnsItsId() async throws {
        let repository = MockBookRepository()
        let sut = CreateBookUseCase(repository: repository)
        
        let returnedId = try await sut.execute(command: .fixture())
        
        let savedBooks = await repository.savedBooks
        
        #expect(savedBooks.count == 1)
        let savedBook = try #require(savedBooks.first)
        #expect(savedBook.id == returnedId)
    }
    
    @Test("The book is created with command's status", arguments: [BookStatus.wishlist, BookStatus.toRead])
    func createsBookWitheRequestedStatus(status: BookStatus) async throws {
        let repository = MockBookRepository()
        let sut = CreateBookUseCase(repository: repository)
        
        _ = try await sut.execute(command: .fixture(status: status))
        
        let savedBook = try #require(await repository.savedBooks.first)
        #expect(savedBook.status == status)
    }
    
    @Test("The creation fails if send invalid status on command", arguments: [BookStatus.reading, BookStatus.finalized, BookStatus.abandoned])
    func createBookWithInvalidRequestedStatus(status: BookStatus) async throws {
        let repository = MockBookRepository()
        let sut = CreateBookUseCase(repository: repository)
        
        await #expect(throws: BookDomainError.invalidStateTransition(from: status, to: status)) {
            _ = try await sut.execute(command: .fixture(status: status))
        }
    }
}
