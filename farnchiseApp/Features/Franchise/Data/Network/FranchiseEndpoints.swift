//
//  FranchiseEndpoints.swift
//  farnchiseApp
//

import Foundation

enum FranchiseEndpoints {
    case list(page: Int, size: Int, sortOrder: String)
    case listByCategory(category: String, page: Int, size: Int, sortOrder: String)
    case detail(id: Int)
    case categories
    case search(query: String, page: Int, size: Int, sortOrder: String)
    case metadata
    case filter(filter: FranchiseFilterRequest)  // ← 새로 추가
    
    var path: String {
        switch self {
        case .list(let page, let size, let sortOrder):
            return "/franchise?page=\(page)&size=\(size)&sortOrder=\(sortOrder)"
            
        case .listByCategory(let category, let page, let size, let sortOrder):
            let encodedCategory = category.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? category
            return "/franchise/category/\(encodedCategory)?page=\(page)&size=\(size)&sortOrder=\(sortOrder)"
            
        case .detail(let id):
            return "/franchise/\(id)"
            
        case .categories:
            return "/franchise/categories"
            
        case .search(let query, let page, let size, let sortOrder):
            let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            return "/franchise/search?query=\(encodedQuery)&page=\(page)&size=\(size)&sortOrder=\(sortOrder)"
            
        case .metadata:
            return "/franchise/meta"
            
        case .filter:
            // Query Parameter는 FranchiseService에서 URLComponents로 추가
            return "/franchise/filter"
        }
    }
}
