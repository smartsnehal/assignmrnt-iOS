//
//  OnboardingView.swift
//  NewsReaderApp-Assign
//
//  Created by snehal on 15/04/26.
//

import SwiftUI

struct OnboardingView: View {

    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isRegularWidth: Bool {
        sizeClass == .regular
    }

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
                .frame(width: isRegularWidth ? 420 : 320, height: isRegularWidth ? 420 : 320)
                .blur(radius: 80)
                .offset(x: isRegularWidth ? -140 : -80, y: isRegularWidth ? -260 : -200)

            Circle()
                .fill(Color(red: 0.4, green: 0.2, blue: 0.9).opacity(0.15))
                .frame(width: isRegularWidth ? 340 : 260, height: isRegularWidth ? 340 : 260)
                .blur(radius: 70)
                .offset(x: isRegularWidth ? 220 : 120, y: isRegularWidth ? 260 : 200)

            VStack(spacing: 0) {
                Spacer()

                // Logo mark
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.brand)
                        .frame(width: isRegularWidth ? 90 : 72, height: isRegularWidth ? 90 : 72)

                    Text("N")
                        .font(.system(size: isRegularWidth ? 50 : 42, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 48)

                // Headline
                VStack(spacing: 16) {
                    Text("Experience news\nat the speed of now.")
                        .font(.system(size: isRegularWidth ? 44 : 36, weight: .bold, design: .default))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(isRegularWidth ? 6 : 4)

                    Text("Stay updated with real-time news\nand trending stories worldwide.")
                        .font(isRegularWidth ? .title3 : .subheadline)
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
                .padding(.bottom, isRegularWidth ? 24 : 16)

                Text("By continuing you agree to our Terms & Privacy Policy")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.35))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, isRegularWidth ? 56 : 40)
            }
            .padding(.horizontal, isRegularWidth ? 40 : 16)
            .frame(maxWidth: isRegularWidth ? 760 : .infinity)
        }
    }
}
