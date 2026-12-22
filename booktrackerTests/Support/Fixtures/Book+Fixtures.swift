//
//  Book+Fixtures.swift
//  booktracker
//
//  Created by Victor rolack on 12-11-26.
//

import Foundation
@testable import booktracker

extension Book {
    static func fixture(
        id: UUID = UUID(),
        title: String = "Dune",
        author: String = "Frank Herbert",
        pages: Int = 600,
        currentPage: Int? = nil,
        ownership: Ownership = .owner,
        status: BookStatus = .wishlist,
        isbn: String? = nil,
        date: Date = Date(timeIntervalSince1970: 1_700_000_000)
    ) throws -> Book {
        var book = try Book(
            id: id,
            title: title,
            author: author,
            pages: pages,
            currentPage: currentPage,
            ownership: ownership,
            status: status == .wishlist ? .wishlist : .toRead,
            isbn: isbn,
            createdAt: date,
        )
        
        switch status {
        case .wishlist, .toRead:
            break
        case .reading:
            try book.startReading(at: date)
        case .finalized:
            try book.startReading(at: date)
            try book.finishReading(at: date)
        case .abandoned:
            try book.startReading(at: date)
            try book.abandon(at: date)
        }
        return book
    }
}
