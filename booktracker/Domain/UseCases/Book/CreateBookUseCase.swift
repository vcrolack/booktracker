//
//  CreateBookUseCase.swift
//  booktracker
//
//  Created by Victor rolack on 17-02-26.
//

import Foundation

enum CreateBookUseCaseError: Error  {
    case duplicated
}

protocol CreateBookUseCaseProtocol {
    func execute(command: CreateBookCommand) async throws -> UUID
}

final class CreateBookUseCase: CreateBookUseCaseProtocol {
    private let repository: BookRepositoryProtocol
    
    init(repository: BookRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(command: CreateBookCommand) async throws -> UUID {
        if let isbn = command.isbn, try await repository.existsBook(withIsbn: isbn) {
            throw CreateBookUseCaseError.duplicated
        }
        
        let newBook = try Book(
            title: command.title,
            author: command.author,
            pages: command.pages,
            ownership: command.ownership,
            status: command.status,
            coverUrl: command.coverUrl,
            isbn: command.isbn,
            editorial: command.editorial,
            genre: command.genre,
            overview: command.overview,
        )
        
        try await repository.save(book: newBook)
        
        return newBook.id
    }
}
