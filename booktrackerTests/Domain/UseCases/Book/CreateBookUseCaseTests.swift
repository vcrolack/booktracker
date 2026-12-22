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
    let boom = DataSourceError.saveFailed("boom")
    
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
        
        await #expect(throws: BookDomainError.invalidInitialStatus(status)) {
            _ = try await sut.execute(command: .fixture(status: status))
        }
    }
    
    @Test("Every field saved is correct")
    func everyFieldOfBookIsCorrect() async throws {
        let command = CreateBookCommand.fixture(
            title: "Dune",
            author: "Frank Herbert",
            pages: 612,
            ownership: .borrowed,
            status: .toRead,
            coverUrl: "cover.jpg",
            isbn: "978-0441013593",
            editorial: "Ace",
            genre: "Sci-Fi",
            overview: "Arrakis..."
        )
        let repository = MockBookRepository()
        let sut = CreateBookUseCase(repository: repository)
        
        _ = try await sut.execute(command: command)
        
        let savedBooks = await repository.savedBooks
        #expect(savedBooks.count == 1)
        
        let savedBook = try #require(savedBooks.first)
        #expect(savedBook.title == command.title)
        #expect(savedBook.author == command.author)
        #expect(savedBook.pages == command.pages)
        #expect(savedBook.ownership == command.ownership)
        #expect(savedBook.status == command.status)
        #expect(savedBook.coverUrl == command.coverUrl)
        #expect(savedBook.isbn == command.isbn)
        #expect(savedBook.editorial == command.editorial)
        #expect(savedBook.genre == command.genre)
        #expect(savedBook.overview == command.overview)
    }
    
    @Test("Rejects invalid commands and nothing is saved", arguments: [
        (CreateBookCommand.fixture(title: "   "), BookDomainError.emptyTitleOrAuthor),
        (CreateBookCommand.fixture(author: "   "), BookDomainError.emptyTitleOrAuthor),
        (CreateBookCommand.fixture(pages: 0), BookDomainError.invalidPageCount),
        (CreateBookCommand.fixture(status: .reading), BookDomainError.invalidInitialStatus(.reading)),
    ])
    func rejectsInvalidCommands(command: CreateBookCommand, expectedError: BookDomainError) async throws {
        let repository = MockBookRepository()
        let sut = CreateBookUseCase(repository: repository)
        
        await #expect(throws: expectedError) {
            _ = try await sut.execute(command: command)
        }
        
        #expect(await repository.savedBooks.isEmpty)
    }
    
    @Test("Save fails")
    func saveFails() async {
        let repository = MockBookRepository(saveError: boom)
        let sut = CreateBookUseCase(repository: repository)
        
        await #expect(throws: boom) {
            _ = try await sut.execute(command: .fixture())
        }
        
        #expect(await repository.savedBooks.isEmpty)
    }
    
    @Test("Duplicated books, throws an error")
    func duplicatedBooksError() async throws {
        let repository = MockBookRepository(books: [try Book.fixture(isbn: "123")])
        let sut = CreateBookUseCase(repository: repository)
        
        await #expect(throws: CreateBookUseCaseError.duplicated) {
            _ = try await sut.execute(command: .fixture(isbn: "123"))
        }
        
        let savedBooks = await repository.savedBooks
        #expect(savedBooks.isEmpty)
    }
    
    @Test("ISBN different save normally")
    func ISBNDiffSaveNormally() async throws {
        let repository = MockBookRepository(books: [try Book.fixture(isbn: "123")])
        let sut = CreateBookUseCase(repository: repository)
        
        let cmd = CreateBookCommand.fixture(isbn: "567")
        
        _ = try await sut.execute(command: cmd)
        
        let savedBooks = await repository.savedBooks
        #expect(savedBooks.count == 1)
    }
    
    @Test("If cmd doesn't have isbn, save normally")
    func saveNormallyWithoutISBN() async throws {
        let repository = MockBookRepository(books: [try Book.fixture(isbn: "123")])
        let sut = CreateBookUseCase(repository: repository)
        
        let cmd = CreateBookCommand.fixture(isbn: nil)
        
        _ = try await sut.execute(command: cmd)
        
        let savedBooks = await repository.savedBooks
        #expect(savedBooks.count == 1)
    }
}
