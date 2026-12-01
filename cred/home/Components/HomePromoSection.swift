import SwiftUI

/// [Figma 144:640](https://www.figma.com/design/8Em1u56aZPgb46USBkO9Jj/CRED?node-id=144-640)
struct HomePromoSection: View {
    let metrics: HomeMetrics

    private static let gradientAngleStart = UnitPoint(x: 0.12, y: 0.17)
    private static let gradientAngleEnd = UnitPoint(x: 0.88, y: 0.83)

    private struct PromoBanner: Identifiable {
        let id: Int
        let from: Color
        let to: Color
    }

    private static let banners: [PromoBanner] = [
        PromoBanner(
            id: 0,
            from: Color(red: 177 / 255, green: 95 / 255, blue: 153 / 255),
            to: Color(red: 242 / 255, green: 137 / 255, blue: 120 / 255)
        ),
        PromoBanner(
            id: 1,
            from: Color(red: 40 / 255, green: 120 / 255, blue: 84 / 255),
            to: Color(red: 14 / 255, green: 56 / 255, blue: 38 / 255)
        ),
        PromoBanner(
            id: 2,
            from: Color(red: 0 / 255, green: 98 / 255, blue: 186 / 255),
            to: Color(red: 12 / 255, green: 13 / 255, blue: 28 / 255)
        ),
        PromoBanner(
            id: 3,
            from: Color(red: 161 / 255, green: 107 / 255, blue: 64 / 255),
            to: Color(red: 97 / 255, green: 54 / 255, blue: 22 / 255)
        ),
        PromoBanner(
            id: 4,
            from: Color(red: 104 / 255, green: 78 / 255, blue: 176 / 255),
            to: Color(red: 41 / 255, green: 28 / 255, blue: 84 / 255)
        ),
    ]

    /// ID of the card snapped to center; drives the page dots. Nil until the user scrolls
    /// (initial centering comes from `defaultScrollAnchor`).
    @State private var centeredBannerID: Int?

    var body: some View {
        VStack(spacing: metrics.scaledContent(32)) {
            bannerCarousel

            VStack(spacing: metrics.scaledContent(20)) {
                promoText
                promoAction
            }
        }
    }

    // MARK: - Banner carousel

    private var bannerCarousel: some View {
        let cardWidth = metrics.scaledContent(250)
        let cardHeight = metrics.scaledContent(234)
        let cardSpacing = metrics.scaledContent(20)
        // Distance between adjacent card centers; drives the 3D falloff.
        let cardStride = cardWidth + cardSpacing

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .center, spacing: cardSpacing) {
                ForEach(Self.banners) { banner in
                    bannerCard(from: banner.from, to: banner.to)
                        .frame(width: cardWidth, height: cardHeight)
                        .visualEffect { content, proxy in
                            let container = proxy.bounds(of: .scrollView) ?? .zero
                            let midX = proxy.frame(in: .scrollView).midX
                            // -1...1: card-center offset from container center, in card strides.
                            let progress = max(-1, min(1, (midX - container.midX) / cardStride))
                            return content
                                .scaleEffect(1 - 0.2 * abs(progress))
                                .rotation3DEffect(
                                    .degrees(-25 * progress),
                                    axis: (x: 0, y: 1, z: 0),
                                    perspective: 0.7
                                )
                        }
                }
            }
            .scrollTargetLayout()
        }
        .frame(height: cardHeight)
        .contentMargins(.horizontal, max((metrics.containerWidth - cardWidth) / 2, 0), for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .defaultScrollAnchor(.center)
        .scrollPosition(id: $centeredBannerID, anchor: .center)
        .scrollClipDisabled()
    }

    private func bannerCard(from: Color, to: Color) -> some View {
        let cornerRadius = metrics.scaledContent(16)
        let innerMargin = metrics.scaledContent(8.75)
        let innerCornerRadius = metrics.scaledContent(4)
        let border = Color(red: 237 / 255, green: 237 / 255, blue: 237 / 255)

        return RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color.white)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(border, lineWidth: 0.25)
            }
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 8)
            .overlay {
                RoundedRectangle(cornerRadius: innerCornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [from, to],
                            startPoint: Self.gradientAngleStart,
                            endPoint: Self.gradientAngleEnd
                        )
                    )
                    .padding(innerMargin)
            }
    }

    // MARK: - Promo text

    private var promoText: some View {
        VStack(spacing: metrics.scaledContent(7)) {
            Text("buy gold or silver.\nget 2% extra")
                .font(AppSansFont.font(size: 16, weight: .bold))
                .foregroundStyle(Color.black)
                .tracking(0.8)
                .multilineTextAlignment(.center)
                .lineSpacing(0)

            Text("live from 19-21 june")
                .font(AppSansFont.font(size: 10, weight: .medium))
                .foregroundStyle(Color(red: 61 / 255, green: 61 / 255, blue: 61 / 255))
                .tracking(0.5)
                .multilineTextAlignment(.center)
        }
        .frame(width: metrics.scaledContent(247))
    }

    // MARK: - Button + dots

    private var promoAction: some View {
        VStack(spacing: metrics.scaledContent(52)) {
            Button {} label: {
                Text("BUY NOW")
                    .font(AppSansFont.font(size: 10, weight: .medium))
                    .foregroundStyle(Color.white)
                    .tracking(0.5)
            }
            .padding(.horizontal, metrics.scaledContent(33))
            .padding(.vertical, metrics.scaledContent(11))
            .background(Color(red: 13 / 255, green: 13 / 255, blue: 13 / 255))
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .buttonStyle(.plain)

            HStack(spacing: metrics.scaledContent(3)) {
                ForEach(Self.banners) { banner in
                    Circle()
                        .fill(banner.id == (centeredBannerID ?? 2) ? Color.black : Color.black.opacity(0.2))
                        .frame(
                            width: metrics.scaledContent(4),
                            height: metrics.scaledContent(4)
                        )
                }
            }
            .animation(.snappy, value: centeredBannerID)
        }
    }
}

#Preview {
    HomePromoSection(metrics: HomeMetrics(containerWidth: 393))
}
