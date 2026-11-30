import SwiftUI

// The sheet that slides up from the bottom to pick or type a coupon code.
struct CouponSheetView: View {
    @EnvironmentObject var cart: CartViewModel
    @Environment(\.dismiss) var dismiss
    @State var typedCode = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("coupons")
                .font(.heading(30)).tracking(-0.9)
                .foregroundColor(.ink)

            // type a code yourself
            HStack(spacing: 8) {
                TextField("Enter code", text: $typedCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .font(.dm(16, .bold))
                    .padding(.horizontal, 18)
                    .frame(height: 52)
                    .background(Color.white)
                    .clipShape(Capsule())

                Button {
                    if cart.applyCoupon(code: typedCode) {
                        dismiss()
                    }
                } label: {
                    Text("apply")
                        .font(.dm(15, .bold))
                        .foregroundColor(.cream)
                        .padding(.horizontal, 22)
                        .frame(height: 52)
                        .background(Color.ink)
                        .clipShape(Capsule())
                }
            }

            if cart.couponError != "" {
                Text(cart.couponError)
                    .font(.dm(13))
                    .foregroundColor(.red)
            }

            // or pick one from the list
            ForEach(Coupon.all) { coupon in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(coupon.code)
                            .font(.dm(16, .heavy))
                        Text(coupon.description)
                            .font(.dm(13))
                            .foregroundColor(.mutedText)
                    }
                    Spacer()
                    Button {
                        if cart.applyCoupon(code: coupon.code) {
                            dismiss()
                        }
                    } label: {
                        Text("apply")
                            .font(.dm(14, .bold))
                            .foregroundColor(.ink)
                            .padding(.horizontal, 18)
                            .frame(height: 40)
                            .background(Color.lime)
                            .clipShape(Capsule())
                    }
                }
                .foregroundColor(.ink)
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }

            Spacer()
        }
        .padding(24)
        .background(Color.appBackground.ignoresSafeArea())
        .onAppear {
            cart.couponError = ""
        }
    }
}
