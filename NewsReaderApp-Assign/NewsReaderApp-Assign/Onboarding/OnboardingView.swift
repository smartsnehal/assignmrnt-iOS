//
//  OnboardingView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct OnboardingView: View {

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some View {
        ZStack {
            // Background gradient — dark slate with subtle warm tint
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.08, blue: 0.12),
                    Color(red: 0.14, green: 0.09, blue: 0.09)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Decorative blurred circles
            Circle()
                .fill(Color.brand.opacity(0.25))
                .frame(width: 320, height: 320)
                .blur(radius: 80)
                .offset(x: -80, y: -200)

            Circle()
                .fill(Color(red: 0.4, green: 0.2, blue: 0.9).opacity(0.15))
                .frame(width: 260, height: 260)
                .blur(radius: 70)
                .offset(x: 120, y: 200)

            VStack(spacing: 0) {
                Spacer()

                // Logo mark
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.brand)
                        .frame(width: 72, height: 72)

                    Text("N")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 48)

                // Headline
                VStack(spacing: 16) {
                    Text("Experience news\nat the speed of now.")
                        .font(.system(size: 36, weight: .bold, design: .default))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)

                    Text("Stay updated with real-time news\nand trending stories worldwide.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }

                Spacer()

                // CTA
                Button {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        hasSeenOnboarding = true
                    }
                } label: {
                    Text("Let's Start")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.brand)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 16)

                Text("By continuing you agree to our Terms & Privacy Policy")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.35))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 40)
            }
            .padding(.horizontal)
        }
    }
}
