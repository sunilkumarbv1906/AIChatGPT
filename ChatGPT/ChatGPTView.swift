//
//  ChatGPTView.swift
//  ChatGPT
//
//  Created by Sunil Kumar on 06/12/24.
//

import SwiftUI
import Combine
import UIKit

struct ChatGPTView: View {
  
  @SwiftUI.Environment(\.dismiss) private var dismiss

  @StateObject var viewModel = ChatGPTViewModel()
  var onDismiss: (() -> Void)?
  
  private var rightBarButton: some View {
    Button(action: {
      dismiss()
      onDismiss?()
    }, label: {
      Text("Close")
        .foregroundColor(.white)
        .font(.headline)
        .fontWeight(.bold)
    }).buttonStyle(.plain)
      .accessibility(label: Text("Close"))
  }
  
  private var placeholderView : some View {
    VStack {
      Image("Vector-1")
        .padding()
        .opacity(0.5)
      Text("No Chat")
        .foregroundColor(.gray)
        .multilineTextAlignment(.center)
    }
  }
  
  private var displayView: some View {
    ScrollView {
      ForEach(viewModel.messages, id: \.id) { message in
        Spacer()
        messageView(message: message)
      }
    }
    .padding()
  }
  
  private var inputView: some View {
    HStack {
      TextField("Write a Message", text: $viewModel.currentInput)
        .textFieldStyle(RoundedBorderTextFieldStyle())
      Button {
        viewModel.sendMessage()
      } label: {
        Text("Send")
      }
    }
    .padding()
  }
  
  var body: some View {
    NavigationStack {
      VStack {
        if viewModel.messages.isEmpty {
          Spacer()
          placeholderView
          Spacer()
        } else {
          displayView
        }
        inputView
      }
      .keyboardAdaptive()
      .navigationBarHidden(false)
      .navigationTitle("Ask ChatGPT")
      .navigationBarItems(trailing: rightBarButton)
      .ignoresSafeArea(.keyboard, edges: .bottom)
      //    .gesture(DragGesture()
      //      .onChanged({ _ in
      //        UIApplication.shared.dismissKeyboard()
      //      }))
    }
  }
  
  func messageView(message: Message) -> some View {
    HStack {
      if message.role == "user" {Spacer()}
      VStack {
//        Text("\(message.createdAt)")
//          .font(.custom("Roboto-Regular", size: 12))
        messageDetailView(message.content)
      }
      if message.role != "user" {Spacer()}
    }
  }
  
  @ViewBuilder
  func messageDetailView(_ message: String)  -> some View {
    if #available(iOS 15.0, *) {
      handleTextMessage(message)
        .textSelection(.enabled)
    } else {
      handleTextMessage(message)
    }
  }
  
  func handleTextMessage(_ message: String)  -> some View {
    Text(message)
      .padding()
      .background(message == "user" ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
      .cornerRadius(20.0)
      .onTapGesture {
        UIPasteboard.general.string = message
      }
  }
}

struct KeyboardAdaptive: ViewModifier {
  @State private var keyboardHeight: CGFloat = 0
  
  func body(content: Content) -> some View {
    content
      .padding(.bottom, keyboardHeight)
      .edgesIgnoringSafeArea(keyboardHeight > 0 ? .bottom : [])
      .onReceive(Publishers.keyboardHeight) {
        keyboardHeight = max($0 - (keyWindow?.safeAreaInsets.bottom ?? 0) , 0) }
  }
}

extension View {
  func keyboardAdaptive() -> some View {
    ModifiedContent(content: self, modifier: KeyboardAdaptive())
  }
}

extension Publishers {
  static var keyboardHeight: AnyPublisher<CGFloat, Never> {
    let willShow = NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
      .compactMap { ($0.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect)?.height }
    
    let willHide = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)
      .map { _ in CGFloat(0) }
    
    return willShow
      .merge(with: willHide)
      .eraseToAnyPublisher()
  }
}

let keyWindow = UIApplication.shared.connectedScenes
  .compactMap({$0 as? UIWindowScene})
  .first?.windows
  .filter({$0.isKeyWindow}).first

#Preview {
  ChatGPTView()
}
