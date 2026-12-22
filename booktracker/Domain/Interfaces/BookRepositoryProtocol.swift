//
//  BookRepositoryProtocol.swift
//  booktracker
//
//  Created by Victor rolack on 17-02-26.
//

import Foundation

struct BookFilter: Equatable {
    var searchItem: String?
    var status: BookStatus?
    var finishYear: Int?
    var ownership: Ownership?
    var author: String?
    var genre: String?
    var ids: Set<UUID>?
    
    var sortBy: SortOption? = .createdAtAscending
    
    enum SortOption {
        case titleAscending
        case createdAtAscending
        case createdAtDescending
        case ratingDescending
    }
}

protocol BookRepositoryProtocol: Sendable {
    func fetchBooks(matching filter: BookFilter?) async throws -> [Book]
    func fetchBook(by id: UUID) async throws -> Book?
    func existsBook(withIsbn isbn: String) async throws -> Bool
    func save(book: Book) async throws
    func delete(bookId: UUID) async throws
}
