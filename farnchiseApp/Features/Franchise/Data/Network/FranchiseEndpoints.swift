// FranchiseEndpoints.swift
// 위치: franchiseApp/Features/Franchise/Data/Remote/FranchiseEndpoints.swift
import Foundation

enum FranchiseEndpoints {
    case list(page: Int, size: Int, sortOrder: String)
    case listByCategory(category: String, page: Int, size: Int, sortOrder: String)
    case detail(id: Int)
    case categories
    case search(query: String, page: Int, size: Int, sortOrder: String)
    case metadata 
    
    var path: String {
        switch self {
        case .list(let page, let size, let sortOrder):
            // Android: GET /franchise?page={page}&size={size}&sortOrder={sortOrder}
            return "/franchise?page=\(page)&size=\(size)&sortOrder=\(sortOrder)"
            
        case .listByCategory(let category, let page, let size, let sortOrder):
            // Android: GET /franchise/category/{category}?page={page}&size={size}&sortOrder={sortOrder}
            let encoded = category.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? category
            return "/franchise/category/\(encoded)?page=\(page)&size=\(size)&sortOrder=\(sortOrder)"
            
        case .detail(let id):
            // Android: GET /franchise/{id}
            return "/franchise/\(id)"
            
        case .categories:
            // Android: GET /franchise/categories
            return "/franchise/categories"
            
        case .search(let query, let page, let size, let sortOrder):
            // Android: GET /franchise/search?query={query}&page={page}&size={size}&sortOrder={sortOrder}
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            return "/franchise/search?query=\(encoded)&page=\(page)&size=\(size)&sortOrder=\(sortOrder)"
            
            
        case .metadata:  // ✅ 새로 추가!
                   return "/franchise/meta"
        }
    }
}
