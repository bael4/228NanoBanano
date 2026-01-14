//
//  VideoGenerationService.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation
import Moya
import ApphudSDK
import Alamofire

enum VideoGenerationService {

    case login(userId: String, bundleId: String)
    case fetchVideoTemplates
    case generateFromImageAndPrompt(imageData: Data, promptText: String, quality: Quality)
    case generate(templateId: Int, imageData: Data)
    case textToVideo(text: String, quality: Quality)
    case fetchStatusVideo(generationId: String)

}

extension VideoGenerationService: TargetType {
    
    var baseURL: URL { URL(string: "https://vewapnew.online/api/v2")! }

    var userId: String {
        UserDefaults.standard.string(forKey: "userId") ?? ""
    }

    var path: String {
        switch self {
        case .login:
            return "/user"
        case .fetchVideoTemplates:
            return "/templatesByCategories"
        case .generateFromImageAndPrompt(_, _, let quality):
            return quality == .high ? "/generate/img2videoExt" : "/generate/img2video"
        case .fetchStatusVideo:
            return "/generationStatus"
        case .generate:
            return "/generate"
        case .textToVideo(_, let quality):
            return quality == .high ? "/generate/txt2videoExt" : "/generate/txt2video"
        }
    }

    var method: Moya.Method {
        switch self {
        case .login, .fetchVideoTemplates, .fetchStatusVideo:
            return .get
        case .generateFromImageAndPrompt, .generate, .textToVideo:
            return .post
        }
    }

    var task: Task {
        switch self {

        case .login(let userId, let bundleId):
            let params: [String: String] = [
                "userId": userId,
                "bundleId": bundleId
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)

        case .fetchVideoTemplates:
            let params: [String: Any] = [
                "isNew": true,
                "bundleId": AppConstants.bundleId,
                "ai": ["pika", "pv"]
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)

        case .generateFromImageAndPrompt(let imageData, let promptText, _):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(imageData), name: "image", fileName: "image.jpg", mimeType: "image/jpeg"),
                MultipartFormData(provider: .data(promptText.data(using: .utf8)!), name: "promptText"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId")
            ]
            return .uploadMultipart(formData)

        case .fetchStatusVideo(let generationId):
            return .requestParameters(parameters: [
                "generationId": generationId,
                "bundleId": AppConstants.bundleId
            ],encoding: URLEncoding.queryString)

        case .generate(let templateId, let imageData):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data("\(templateId)".data(using: .utf8)!), name: "templateId"),
                MultipartFormData(provider: .data(imageData), name: "image", fileName: "image.jpg", mimeType: "image/jpeg"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId"),
            ]
            return .uploadMultipart(formData)

        case .textToVideo(let text, _):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(text.data(using: .utf8)!), name: "promptText"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId"),
            ]
            return .uploadMultipart(formData)
        }
    }
    
    var headers: [String: String]? {
        return ["Authorization": "Bearer \(AppConstants.videoToken)"]
    }

}


