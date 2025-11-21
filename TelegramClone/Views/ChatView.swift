import SwiftUI

struct ChatView: View {
    @ObservedObject var messageService: LocalMessageService
    let currentUserID: String
    let otherUserID: String
    @State private var text: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // لیست پیام‌ها
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messageService.fetchConversation(with: otherUserID, for: currentUserID)) { message in
                            MessageBubble(message: message, isCurrentUser: message.from == currentUserID) {
                                // حذف پیام با Tap & Hold
                                messageService.delete(message: message, for: currentUserID, otherID: otherUserID)
                            }
                        }
                    }
                    .padding(.vertical)
                }
                .onChange(of: messageService.fetchConversation(with: otherUserID, for: currentUserID).count) { _ in
                    // اسکرول به آخر
                    if let lastID = messageService.fetchConversation(with: otherUserID, for: currentUserID).last?.id {
                        withAnimation {
                            proxy.scrollTo(lastID, anchor: .bottom)
                        }
                    }
                }
            }
            
            Divider()
            
            // بخش تایپ و ارسال
            HStack(spacing: 12) {
                TextField("پیام خود را بنویسید...", text: $text)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                
                Button(action: sendMessage) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(12)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
                .buttonStyle(TelegramButtonStyle())
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemBackground))
        }
        .navigationTitle("Chat")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func sendMessage() {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let message = Message(
            from: currentUserID,
            to: otherUserID,
            text: text,
            type: .text
        )
        messageService.send(message: message)
        text = ""
    }
}

// حباب پیام
struct MessageBubble: View {
    let message: Message
    let isCurrentUser: Bool
    var onDelete: () -> Void
    
    var body: some View {
        HStack {
            if isCurrentUser { Spacer() }
            
            Text(message.text ?? "")
                .padding(12)
                .background(isCurrentUser ? Color.blue : Color.gray.opacity(0.2))
                .foregroundColor(isCurrentUser ? .white : .black)
                .cornerRadius(16)
                .id(message.id)
                .contextMenu {
                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Label("حذف پیام", systemImage: "trash")
                    }
                }
            
            if !isCurrentUser { Spacer() }
        }
        .padding(.horizontal)
    }
}

// استایل دکمه سفارشی
struct TelegramButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}
