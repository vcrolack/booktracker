//
//  CreateBookCommand+Fixtures.swift
//  booktracker
//
//  Created by Victor rolack on 22-12-26.
//

import Foundation
@testable import booktracker

extension CreateBookCommand {
    static func fixture(
        title: String = "Dune",
        author: String = "Frank Herbert",
        pages: Int = 600,
        ownership: Ownership = .owner,
        status: BookStatus = .wishlist,
        coverUrl: String? = nil,
        isbn: String? = nil,
        editorial: String? = nil,
        genre: String? = nil,
        overview: String? = nil
    ) -> CreateBookCommand {
        CreateBookCommand(title: title, author: author, pages: pages, ownership: ownership, status: status, isbn: isbn, coverUrl: coverUrl, editorial: editorial, genre: genre, overview: overview, currentPage: 0)
    }
}
