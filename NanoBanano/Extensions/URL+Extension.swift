//
//  URL+Extension.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation

extension URL {
    var normalized: NSURL {
        let clean = deletingQuery()
        return clean as NSURL
    }
}

extension URL {
   func deletingQuery() -> URL {
       var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
       components?.query = nil
       return components?.url ?? self
   }
}

