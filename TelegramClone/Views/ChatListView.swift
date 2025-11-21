import SwiftUI
import UIKit

struct ChatView: View {
    @EnvironmentObject var accountManager: AccountManager
    @EnvironmentObject var msgService: LocalMessageService
    var otherID: String

    @State private var text = ""
    @FocusState private var isInputFocused: Bool

    @State private var replyTo: Message? = nil
    @State private var draggingMessageID: String?
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            messagesSection
            inputSection
        }
        .background(Color(.systemGray6))
        .navigationTitle(otherID)
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                avatarButton
            }
        }
        .onTapGesture { isInputFocused = false }
    }

    // MARK: - Messages Section
    private var messagesSection: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(msgService.fetchConversation(with: otherID, for: accountManager.currentUser?.id ?? ""),
                            id: \.id) { msg in
                        messageRow(for: msg)
                            .id(msg.id)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .onAppear { scrollToBottom(proxy: proxy) }
            .onChange(of: msgService.fetchConversation(with: otherID, for: accountManager.currentUser?.id ?? "").count) { _ in
                scrollToBottom(proxy: proxy)
            }
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        let messages = msgService.fetchConversation(with: otherID, for: accountManager.currentUser?.id ?? "")
        if let lastMessage = messages.last {
            withAnimation(.easeOut(duration: 0.25)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }

    // MARK: - Message Row
    private func messageRow(for message: Message) -> some View {
        let isDraggingThis = draggingMessageID == message.id

        return HStack {
            if message.from == accountManager.currentUser?.id {
                Spacer(minLength: 60)

                VStack(alignment: .trailing, spacing: 4) {
                    messageContentView(message: message)
                        .id(message.id)
                        .offset(x: isDraggingThis ? dragOffset : 0)
                        .gesture(swipeToReplyGesture(for: message))
                        .contextMenu {
                            Button {
                                triggerImpactHaptic(.light)
                                replyTo = message
                                isInputFocused = true
                            } label {
                                Label("Reply", systemImage: "arrowshape.turn.up.left")
                            }

                            Button {
                                triggerImpactHaptic(.light)
                                UIPasteboard.general.string = message.text ?? ""
                            } label {
                                Label("Copy", systemImage: "doc.on.doc")
                            }

                            Button(role: .destructive) {
                                triggerNotificationHaptic(.warning)
                                msgService.delete(message: message)
                            } label {
                                Label("Delete", systemImage: "trash")
                            }
                        }

                    HStack(spacing: 4) {
                        Text(formatTime(message.timestamp))
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)

                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.blue)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    messageContentView(message: message)
                        .id(message.id)
                        .offset(x: isDraggingThis ? dragOffset : 0)
                        .gesture(swipeToReplyGesture(for: message))
                        .contextMenu {
                            Button {
                                triggerImpactHaptic(.light)
                                replyTo = message
                                isInputFocused = true
                            } label {
                                Label("Reply", systemImage: "arrowshape.turn.up.left")
                            }

                            Button {
                                triggerImpactHaptic(.light)
                                UIPasteboard.general.string = message.text ?? ""
                            } label {
                                Label("Copy", systemImage: "doc.on.doc")
                            }

                            Button(role: .destructive) {
                                triggerNotificationHaptic(.warning)
                                msgService.delete(message: message)
                            } label {
                                Label("Delete", systemImage: "trash")
                            }
                        }

                    Text(formatTime(message.timestamp))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .padding(.leading, 8)
                }
                Spacer(minLength: 60)
            }
        }
        .padding(.vertical, 2)
        .animation(.easeInOut, value: dragOffset)
    }

    // MARK: - Message bubble
    private func messageContentView(message: Message) -> some View {
        Group {
            if message.from == accountManager.currentUser?.id {
                Text(message.text ?? "")
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(colors: [Color.blue, Color.blue.opacity(0.8)],
                                       startPoint: .topLeading,
                                       endPoint: .bottomTrailing)
                    )
                    .clipShape(MessageBubble(isFromCurrentUser: true))
            } else {
                Text(message.text ?? "")
                    .font(.system(size: 16))
                    .foregroundColor(.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray5))
                    .clipShape(MessageBubble(isFromCurrentUser: false))
            }
        }
        .overlay(
            Group {
                if replyTo?.id == message.id {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.blue.opacity(0.6), lineWidth: 1)
                        .padding(-4)
                }
            }
        )
    }

    // MARK: - Swipe gesture
    private func swipeToReplyGesture(for message: Message) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .local)
            .onChanged { value in
                if value.translation.width > 0 {
                    draggingMessageID = message.id
                    dragOffset = min(value.translation.width, 120)
                }
            }
            .onEnded { value in
                if value.translation.width > 80 {
                    triggerNotificationHaptic(.success)
                    withAnimation(.spring()) { dragOffset = 40 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        replyTo = message
                        isInputFocused = true
                    }
                }
                withAnimation(.easeOut) {
                    dragOffset = 0
                    draggingMessageID = nil
                }
            }
    }

    // MARK: - Input Section
    private var inputSection: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(.systemGray4))
                .frame(height: 0.5)

            if let replyingTo = replyTo {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Replying to")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                        Text(shortPreview(of: replyingTo.text ?? ""))
                            .font(.system(size: 14))
                            .lineLimit(1)
                    }
                    Spacer()
                    Button {
                        triggerImpactHaptic(.light)
                        withAnimation { replyTo = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(.systemGray5))
            }

            HStack(spacing: 12) {
                Button(action: {}) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.blue)
                }

                HStack(spacing: 8) {
                    TextField("پیام بنویسید...", text: $text, axis: .vertical)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.system(size: 16))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color(.systemGray5))
                        .clipShape(Capsule())
                        .focused($isInputFocused)
                        .onSubmit { sendMessage() }

                    Button(action: sendMessage) {
                        Image(systemName: text.trimmingCharacters(in: .whitespaces).isEmpty ? "mic.fill" : "arrow.up.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(text.trimmingCharacters(in: .whitespaces).isEmpty ? .gray : .blue)
                    }
                    .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
        }
    }

    // MARK: - Avatar Button
    private var avatarButton: some View {
        Button(action: {}) {
            Circle()
                .fill(LinearGradient(colors: [.purple, .blue],
                                     startPoint: .topLeading,
                                     endPoint: .bottomTrailing))
                .frame(width: 32, height: 32)
                .overlay {
                    Text(String(otherID.prefix(1)).uppercased())
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                }
        }
    }

    // MARK: - Send Message
    private func sendMessage() {
        guard let me = accountManager.currentUser?.id,
              !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let msg = Message(from: me, to: otherID, text: text)

        msgService.send(message: msg)

        text = ""
        withAnimation { replyTo = nil }
    }

    // MARK: - Helpers
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "fa_IR")
        return formatter.string(from: date)
    }

    private func shortPreview(of text: String) -> String {
        text.count > 80 ? String(text.prefix(80)) + "…" : text
    }

    private func triggerNotificationHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let g = UINotificationFeedbackGenerator()
        g.prepare()
        g.notificationOccurred(type)
    }

    private func triggerImpactHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let g = UIImpactFeedbackGenerator(style: style)
        g.prepare()
        g.impactOccurred()
    }
}

// MARK: - Message bubble shape
struct MessageBubble: Shape {
    let isFromCurrentUser: Bool
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: isFromCurrentUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight],
            cornerRadii: CGSize(width: 18, height: 18)
        )
        return Path(path.cgPath)
    }
}
