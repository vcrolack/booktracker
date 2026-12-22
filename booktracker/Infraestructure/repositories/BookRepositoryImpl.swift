//
//  BookRepositoryImpl.swift
//  booktracker
//
//  Created by Victor rolack on 24-02-26.
//

import Foundation

final class BookRepositoryImpl: BookRepositoryProtocol {
    private let localDataSource: BookLocalDataSourceProtocol
    
    init(localDataSource: BookLocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }
    
    func save(book: Book) async throws {
        try await localDataSource.save(book: book)
    }
    
    func fetchBook(by id: UUID) async throws -> Book? {
        return try await localDataSource.fetchBook(by: id)
    }
    
    func existsBook(withIsbn isbn: String) async throws -> Bool {
        return try await localDataSource.existsBook(withIsbn: isbn)
    }
    
    func fetchBooks(matching filter: BookFilter?) async throws -> [Book] {
       return try await localDataSource.fetchBooks(matching: filter)
    }
    
    func delete(bookId: UUID) async throws {
        try await localDataSource.deleteBook(by: bookId)
    }
}
