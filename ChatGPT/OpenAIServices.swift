//
//  ChatGPTViewModel.swift
//  ChatGPT
//
//  Created by Sunil Kumar on 06/12/24.
//

import Foundation

struct OpenAIServices {
  
  func sendMessage(messages: [Message], completion: @escaping(OpenAIChatResponse) -> Void) {
    let bearerToken: String = "Give you Personnal Access token here"
    let apiUrl = "https://api.openai.com/v1/chat/completions"
    guard let url = URL(string: apiUrl) else {
      fatalError("Missing URL")
    }
    var urlRequest = URLRequest(url: url)
    urlRequest.httpMethod = "POST"
    urlRequest.addValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
    urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")
    
    var openAIMessages: [[String: String]] = []
    for message in messages {
      openAIMessages.append(["role": message.role, "content": message.content])
    }
    let jsonbody: [String: Any] = [
      "model": "gpt-3.5-turbo",
      "messages": openAIMessages
    ]
    let jsonData = try? JSONSerialization.data(withJSONObject: jsonbody, options: [])
    urlRequest.httpBody = jsonData
    
    let task =  URLSession.shared.dataTask(with: urlRequest) { data, _, error in
      if let error {
        return
      }
      guard let data  else { return }
      do {
        let responseData  = try JSONDecoder().decode(OpenAIChatResponse.self, from: data)
        completion(responseData)
      } catch {
      }
    }
    task.resume()
  }
}

struct OpenAIChatResponse: Codable {
  let id: String
  let object: String
  let created: Int
  var choices: [OpenAIChatChoice]
}

struct OpenAIChatChoice: Codable {
  var index: Int?
  var message: OpenAIChatMessages
  var finish_reason: String?
}

struct OpenAIChatMessages: Codable {
  var role: String
  var content: String
}
