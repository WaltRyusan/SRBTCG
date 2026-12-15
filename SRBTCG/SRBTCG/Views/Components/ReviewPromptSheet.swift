//
//  ReviewPromptSheet.swift
//  SRBTCG
//
//  満足度を聞いてから評価先を振り分けるシート。
//
//  「はい」と答えた人だけを App Store のレビューへ流し、
//  「いいえ」はフォームで受ける。低評価をストアに直接書かれるのを防ぎ、
//  改善点は自分に届くようにするため（共通スキル `review-and-feedback`）。
//  他の3アプリ（ポケタイプ・イカブキ・コードトーン）と同じ作り。
//

import SwiftUI
import StoreKit

/// 満足度への答え
enum ReviewAnswer {
    /// 役に立っている → App Store のレビューへ
    case helpful
    /// 役に立っていない → フィードバックフォームへ
    case notHelpful
    /// あとで
    case later
}

struct ReviewPromptSheet: View {
    let onAnswer: (ReviewAnswer) -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "heart.fill")
                .font(.system(size: 34))
                .foregroundStyle(.pink)
                .padding(.top, 28)

            VStack(spacing: 6) {
                Text("いつもご利用ありがとうございます🙏")
                    .font(.system(size: 15))
                    .foregroundColor(AppColors.textSecondary)

                Text("このアプリを気に入っていただけましたか？")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)

            VStack(spacing: 8) {
                Button {
                    onAnswer(.helpful)
                } label: {
                    Text("はい")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(AppColors.buttonPrimary, in: RoundedRectangle(cornerRadius: 10))
                        .foregroundColor(AppColors.buttonText)
                }

                Button {
                    onAnswer(.notHelpful)
                } label: {
                    Text("いいえ")
                        .font(.system(size: 15))
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 10))
                        .foregroundColor(AppColors.textPrimary)
                }

                Button("あとで") {
                    onAnswer(.later)
                }
                .font(.system(size: 13))
                .foregroundColor(AppColors.textSecondary)
                .padding(.top, 2)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .presentationDetents([.height(330)])
    }
}

/// 広告が始まることを事前に知らせる画面（起動3回目、レビュー依頼のあとに1回だけ）
///
/// 何の予告もなく広告が出ると「急に広告だらけになった」と受け取られる。
/// 先に一度伝えておくことで、その反応を減らす。
/// 7本とも同じ構成・文言にそろえている（2026-12-09 ユーザー判断。イカブキの形が元）。
/// 色だけ各アプリのアクセント色と背景を使う。
struct AdWarningSheet: View {
    /// 「無料で続ける」。告知を閉じる
    let onContinue: () -> Void
    /// 「広告解除する」。告知を閉じたあと、インフォ画面を開く（呼び出し側で行う）
    let onRemoveAds: () -> Void

    var body: some View {
        // 横向きや小さい画面でも収まるよう、入りきらないときはスクロールする
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 24) {
                    Spacer()

                    // アイコン
                    ZStack {
                        Circle()
                            .fill(AppColors.golden.opacity(0.15))
                            .frame(width: 100, height: 100)
                        Image(systemName: "info.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50)
                            .foregroundStyle(AppColors.golden)
                    }

                    // タイトル
                    Text("お試し期間が終了しました")
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.textPrimary)

                    // 説明文
                    VStack(spacing: 16) {
                        Text("このアプリは無料でお楽しみいただけます🐟")
                            .font(.headline)
                            .foregroundStyle(AppColors.textPrimary)

                        Text("次回起動時から1日1回\n起動時に広告が表示されます。\n広告収入で開発を続けているので、\n何卒ご協力のほどお願いいたします🙇‍♂️")
                            .font(.body)
                            .foregroundStyle(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)

                        // AdMob の決まりで、アプリ起動広告は最大5秒で閉じるボタンが出る（2026-12-09 確認）
                        Text("広告は5秒ほどで閉じられます")
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                    }

                    Spacer()

                    // ボタン
                    VStack(spacing: 10) {
                        Button(action: onContinue) {
                            Text("無料で続ける")
                                .font(.headline.bold())
                                .foregroundStyle(AppColors.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.gray.opacity(0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button(action: onRemoveAds) {
                            Text("広告解除する")
                                .font(.headline.bold())
                                .foregroundStyle(Color.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(AppColors.golden)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: 500)

                    Spacer()
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: geo.size.height)
            }
        }
        .background(AppColors.background.ignoresSafeArea())
        .presentationDetents([.large])
    }
}

#Preview {
    ReviewPromptSheet { _ in }
}
