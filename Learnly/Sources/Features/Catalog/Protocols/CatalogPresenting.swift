//
//  CatalogPresenting.swift
//  Learnly
//
//  Created by Kirill Pukhov on 30.11.2026.
//

import Observation
import Core

enum CatalogState: Equatable {
    case loading
    case loaded([Course])
    case empty
    case error(String)
}

@MainActor
protocol CatalogPresenting: AnyObject, Observable {
    var state: CatalogState { get }

    func loadIfNeeded() async

    func reload() async

    func refresh() async

    func didSelectCourse(with id: Course.ID)
}
