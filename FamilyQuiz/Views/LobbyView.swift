//
//  LobbyView.swift
//  Multi-User Family Quiz Arena
//
//  Lobby screen where players join before game starts
//  Shows connected players and waiting for players to join
//

import SwiftUI

struct LobbyView: View {
    @ObservedObject var viewModel: GameViewModel
    @FocusState private var startButtonFocused: Bool

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.15, green: 0.25, blue: 0.5),
                    Color(red: 0.25, green: 0.15, blue: 0.45)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 50) {
                // Header
                VStack(spacing: 20) {
                    Text("🎮")
                        .font(.system(size: 100))

                    Text("Game Lobby")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.white)

                    Text("Waiting for players to join...")
                        .font(.system(size: 35))
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.top, 60)

                // Players grid
                if viewModel.players.isEmpty {
                    VStack(spacing: 30) {
                        Image(systemName: "person.2.circle")
                            .font(.system(size: 120))
                            .foregroundColor(.white.opacity(0.3))

                        Text("No players connected yet")
                            .font(.system(size: 38))
                            .foregroundColor(.white.opacity(0.6))

                        Text("Connect via iPhone or add test players")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 30) {
                            ForEach(viewModel.players) { player in
                                PlayerCard(player: player)
                            }
                        }
                        .padding(.horizontal, 80)
                    }
                }

                // Action buttons
                HStack(spacing: 40) {
                    // Add test player button
                    Button(action: {
                        SoundManager.shared.playPlayerJoin()
                        let avatars = ["🦊", "🐻", "🦁", "🐯", "🐼", "🐨", "🐸", "🐙"]
                        let names = ["Alex", "Sam", "Jordan", "Casey", "Morgan", "Riley", "Quinn", "Taylor"]
                        let randomAvatar = avatars.randomElement() ?? "👤"
                        let randomName = names.randomElement() ?? "Player"
                        viewModel.addTestPlayer(name: randomName, avatar: randomAvatar)
                    }) {
                        HStack(spacing: 20) {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 35))
                            Text("Add Test Player")
                                .font(.system(size: 35, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 45)
                        .padding(.vertical, 30)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.blue.opacity(0.7))
                        )
                    }
                    .buttonStyle(PlainButtonStyle())

                    // Start game button
                    Button(action: {
                        SoundManager.shared.playGameStart()
                        viewModel.startGame()
                    }) {
                        HStack(spacing: 20) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 35))
                            Text("Start Game")
                                .font(.system(size: 35, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 60)
                        .padding(.vertical, 30)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(viewModel.players.isEmpty ? Color.gray.opacity(0.5) : Color.green)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(viewModel.players.isEmpty)
                    .focused($startButtonFocused)

                    // Cancel button
                    Button(action: {
                        SoundManager.shared.playButtonTap()
                        viewModel.returnToMenu()
                    }) {
                        HStack(spacing: 20) {
                            Image(systemName: "xmark.circle")
                                .font(.system(size: 35))
                            Text("Cancel")
                                .font(.system(size: 35, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 45)
                        .padding(.vertical, 30)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.red.opacity(0.7))
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.bottom, 60)
            }

            // Pulsing connection indicator
            VStack {
                HStack {
                    Spacer()
                    HStack(spacing: 15) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 20, height: 20)
                            .opacity(0.8)
                            .scaleEffect(1.2)
                            .animation(.easeInOut(duration: 1.0).repeatForever(), value: UUID())

                        Text("Hosting")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.horizontal, 35)
                    .padding(.vertical, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.black.opacity(0.3))
                    )
                    .padding(.trailing, 50)
                }
                .padding(.top, 50)

                Spacer()
            }
        }
    }
}

// MARK: - Player Card Component

struct PlayerCard: View {
    let player: Player

    var body: some View {
        VStack(spacing: 20) {
            Text(player.avatar)
                .font(.system(size: 80))

            Text(player.name)
                .font(.system(size: 35, weight: .semibold))
                .foregroundColor(.white)

            HStack(spacing: 10) {
                Circle()
                    .fill(player.isConnected ? Color.green : Color.gray)
                    .frame(width: 15, height: 15)

                Text(player.isConnected ? "Connected" : "Disconnected")
                    .font(.system(size: 25))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 10)
    }
}

// MARK: - Preview

struct LobbyView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = GameViewModel()
        viewModel.addTestPlayer(name: "Alex", avatar: "🦊")
        viewModel.addTestPlayer(name: "Sam", avatar: "🐻")
        viewModel.addTestPlayer(name: "Jordan", avatar: "🦁")

        return LobbyView(viewModel: viewModel)
    }
}
