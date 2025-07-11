//
//  ChatGPTViewModel.swift
//  ChatGPT
//
//  Created by Sunil Kumar on 06/12/24.
//

import Foundation
import UIKit

class ChatGPTViewModel: ObservableObject {
  @Published var messages = [Message]()
  @Published var currentInput: String = ""
  private let openAIService = OpenAIServices()
  
  func sendMessage() {
    let newMessage = Message(id: UUID(), role: "user", content: currentInput, createdAt: Date())
    self.messages.append(newMessage)
    self.currentInput = ""
    Task {
      self.openAIService.sendMessage(messages: self.messages) { response in
        
        guard let receivedAIMessage = response.choices.first?.message else {
          return
        }
        let receivedMessage = Message(id: UUID(), role: receivedAIMessage.role,
                                      content: receivedAIMessage.content, createdAt: Date())
        DispatchQueue.main.async {
          self.messages.append(receivedMessage)
        }
      }
    }
  }
}

struct Message: Decodable {
  var id: UUID
  var role: String
  var content: String
  var createdAt: Date
}
