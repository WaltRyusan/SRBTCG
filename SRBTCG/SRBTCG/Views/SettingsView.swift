//
//  SettingsView.swift
//  SRBTCG
//
//  設定画面
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    @State private var showsDeveloperApps = false
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appStrings: AppStrings
    @EnvironmentObject var purchaseManager: PurchaseManager
    
    @State private var showLanguageSelect = false
    @State private var showPurchaseView = false
    @State private var showAbout = false
    @State private var showDocumentPicker = false

    /// データ管理（エクスポート/インポート）を表示するか
    /// v2で提供予定のため、v1ではfalseにしている
    private static let showsDataManagement = false
    @State private var showShareSheet = false
    @State private var exportURL: URL?
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    /// アプリの表示名（Info.plistから取るのでコード側で二重管理しない）
    private var appDisplayName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? "サモランガイド"
    }

    /// 購入済みの項目にはチェックを出す
    private func isPurchased(_ ids: [String]) -> Bool {
        ids.contains { purchaseManager.purchasedProducts.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 他の画面と同じ背景にして、設定だけ浮かないようにする
                AnimatedGradientBackground()

                LiquidShapeView()
                    .ignoresSafeArea()
                    .opacity(0.3)

                List {
                    // 購入（v1 は広告非表示のみ。STT+Export は v2 で共有機能と一緒に出す）
                    Section {
                        Button {
                            showPurchaseView = true
                        } label: {
                            MenuRow(
                                icon: "crown.fill",
                                title: appStrings.purchaseAdFree,
                                color: .yellow,
                                isChecked: isPurchased([
                                    PurchaseManager.productAdFree,
                                    PurchaseManager.productPremiumBundle
                                ])
                            )
                        }
                        .buttonStyle(.plain)
                        // 購入の行だけ黄色の背景にする。行の背景は Button の外側に付けないと効かない
                        .listRowBackground(Color.yellow.opacity(0.1))

                        Button(action: restorePurchases) {
                            MenuRow(
                                icon: "arrow.clockwise",
                                title: appStrings.purchaseRestore,
                                color: .green,
                                // 復元はAppStoreとの通信を待つ。
                                // 何も出ないと固まったように見えていた。
                                isLoading: purchaseManager.isLoading
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(purchaseManager.isLoading)
                    }

                    // 表示設定
                    Section {
                        Button {
                            showLanguageSelect = true
                        } label: {
                            MenuRow(
                                icon: "globe",
                                title: appStrings.languageSetting,
                                color: .teal,
                                subtitle: appStrings.currentLanguage.displayName
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // データ管理
                    // エクスポート/インポートはv2で提供予定のため非表示。
                    // 実装（exportData / importData）は残してある。
                    if Self.showsDataManagement {
                        Section {
                            Button(action: exportData) {
                                MenuRow(icon: "square.and.arrow.up", title: appStrings.exportData, color: .blue)
                            }
                            .buttonStyle(.plain)

                            Button(action: importData) {
                                MenuRow(icon: "square.and.arrow.down", title: appStrings.importData, color: .blue)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // 問い合わせ・紹介
                    Section {
                        // レビュー導線とは別に、いつでも意見を送れる入口を用意する
                        Button {
                            if let url = URL(string: SupportLinks.feedbackForm) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            MenuRow(
                                icon: "bubble.left.and.text.bubble.right.fill",
                                title: "ご意見・ご要望",
                                color: .green
                            )
                        }
                        .buttonStyle(.plain)

                        // 気に入った人が友達に薦められるようにする。
                        // 広告や課金より角が立たない形で広がる導線。
                        ShareLink(item: SupportLinks.shareMessage) {
                            MenuRow(
                                icon: "square.and.arrow.up.fill",
                                title: "このアプリを共有する",
                                color: .orange
                            )
                        }
                        .buttonStyle(.plain)

                        // 同じ開発者のほかのアプリを、アプリ内ブラウザで見せる
                        Button {
                            showsDeveloperApps = true
                        } label: {
                            MenuRow(icon: "square.grid.2x2.fill", title: "開発者のほかのアプリ", color: .indigo)
                        }
                        .buttonStyle(.plain)
                        .fullScreenCover(isPresented: $showsDeveloperApps) {
                            SafariView(url: URL(string: SupportLinks.developerApps)!) { showsDeveloperApps = false }
                                .ignoresSafeArea()
                        }
                    }

                    // アプリ情報
                    Section {
                        Button {
                            showAbout = true
                        } label: {
                            MenuRow(icon: "info.circle.fill", title: appStrings.aboutApp, color: .purple)
                        }
                        .buttonStyle(.plain)

                        Link(destination: URL(string: SupportLinks.support)!) {
                            MenuRow(icon: "questionmark.circle.fill", title: "サポート", color: .blue)
                        }

                        Link(destination: URL(string: SupportLinks.privacyPolicy)!) {
                            MenuRow(icon: "hand.raised.fill", title: "プライバシーポリシー", color: .gray)
                        }

                        Link(destination: URL(string: SupportLinks.terms)!) {
                            MenuRow(icon: "doc.text.fill", title: "利用規約", color: .gray)
                        }
                    }

                    // 一覧の末尾に、非公式アプリである旨の注記を出す（文言が長い言語でも折り返して崩れないようにする）
                    // バージョンは「アプリについて」に集約したので、ここには出さない
                    Text(appStrings.unofficialNotice)
                        .font(.system(size: 12))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundColor(AppColors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    // 「設定」ではなくアプリ名を出す。
                    // ここは設定だけでなく、使い方や問い合わせも含む入口のため。
                    Text(appDisplayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(AppColors.primary)
                    }
                }
            }
            .sheet(isPresented: $showLanguageSelect) {
                LanguageChangeView()
                    .environmentObject(appStrings)
            }
            .sheet(isPresented: $showPurchaseView) {
                PurchaseView()
                    .environmentObject(appStrings)
                    .environmentObject(purchaseManager)
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
                    .environmentObject(appStrings)
            }
            .alert(alertMessage, isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            }
        }
    }

    private func exportData() {
        if let url = DataManager.shared.exportAllData() {
            exportURL = url
            showShareSheet = true
        } else {
            alertMessage = appStrings.noDataToExport
            showAlert = true
        }
    }
    
    private func importData() {
        showDocumentPicker = true
    }
    
    private func restorePurchases() {
        Task {
            _ = await purchaseManager.restorePurchases()
            // TODO: 結果表示
        }
    }
}

struct LanguageChangeView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appStrings: AppStrings
    @State private var selectedLanguage: AppLanguage
    
    init() {
        _selectedLanguage = State(initialValue: AppStrings.shared.currentLanguage)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background
                    .ignoresSafeArea()
                
                List {
                    ForEach(AppLanguage.allCases, id: \.self) { language in
                        Button(action: { selectedLanguage = language }) {
                            HStack {
                                Text(language.displayName)
                                    .foregroundColor(AppColors.textPrimary)
                                Spacer()
                                if selectedLanguage == language {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(AppColors.primary)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(appStrings.languageSetting)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(appStrings.cancel) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        appStrings.saveLanguage(selectedLanguage)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PurchaseView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appStrings: AppStrings
    @EnvironmentObject var purchaseManager: PurchaseManager

    /// 購入処理の待ち。ボタンにインジケータを出す
    @State private var isPurchasing = false
    /// タイトルを出すか。下へ動かすと、カードの見出しがタイトルのすぐ下に来て
    /// 同じ文字が2つ並ぶので、下へ動かしている間はタイトルを隠す。
    /// いちばん上にいるときと、途中でも上向きに少し戻したときは出す（2026-12-30 ユーザー決定）
    @State private var isTitleVisible = true
    /// 向きを判定する基準の位置。タイトルが出ている間はいちばん上まで戻った位置、
    /// 隠れている間はいちばん下まで進んだ位置を覚えておき、そこからの移動量で切り替える
    @State private var titleAnchorOffset: CGFloat = 0
    /// タイトルの出し入れに必要な移動量。
    /// 0 だと、指を置いただけのわずかな揺れでタイトルが点滅する
    private static let titleToggleDistance: CGFloat = 8

    /// v1 で売る唯一の商品（広告除去）。取得できるまでは nil
    private var removeAdsProduct: Product? {
        purchaseManager.products.first { $0.id == PurchaseManager.productAdFree }
    }

    /// 購入済みか（メニューのチェックと同じ判定。バンドルも含む）
    private var isAdFreePurchased: Bool {
        [PurchaseManager.productAdFree, PurchaseManager.productPremiumBundle]
            .contains { purchaseManager.purchasedProducts.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 他の画面と同じ背景にする
                AnimatedGradientBackground()

                LiquidShapeView()
                    .ignoresSafeArea()
                    .opacity(0.3)

                // 購入画面だけ、背景全体に暗い幕を重ねる（背景の部品はほかの画面と共用なので、部品側は変えない）
                AppColors.purchaseBackgroundDim
                    .ignoresSafeArea()
                    // 背景なのでタップ判定に載せない
                    .allowsHitTesting(false)

                ScrollView {
                    VStack(spacing: 24) {
                        crownHeader
                        adDescription
                        purchaseCard

                        restoreAndNotes

                        Spacer(minLength: 40)
                    }
                    .padding()
                }
                // 動かした量を、いちばん上を 0 とした値で受け取る。
                // contentOffset はバーの分だけ負の値から始まるので、contentInsets.top を足して 0 始まりにする。
                // 上端・下端で引っ張って跳ね返る分は範囲外の値になるので、端の値に丸めて向きの判定から除く
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    let offset = geometry.contentOffset.y + geometry.contentInsets.top
                    // containerSize はバーなどの分（contentInsets）を除いた高さなので、差がそのまま下端の位置になる
                    let maxOffset = geometry.contentSize.height - geometry.containerSize.height
                    return min(max(offset, 0), max(maxOffset, 0))
                } action: { _, offset in
                    updateTitleVisibility(offset: offset)
                }
            }
            // 下へ動かしている間はタイトルを空にして隠す（× は残す）
            .navigationTitle(isTitleVisible ? appStrings.purchaseAdFree : "")
            .navigationBarTitleDisplayMode(.inline)
            // タイトルの後ろに帯を出さない（ほかのアプリの購入画面とそろえる。2026-12-30 ユーザー決定）
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                // 丸いガラスの背景を付けず、× だけにする（2026-12-30 ユーザー決定）
                plainToolbarItem(placement: .navigationBarTrailing) {
                    // 文字よりアイコンの方が、どの言語でも同じ幅で収まる
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .task {
            await purchaseManager.loadProducts()
        }
    }

    // MARK: - タイトルの出し入れ

    /// 動かした向きを見て、タイトルを出すか隠すかを決める。
    /// - Parameter offset: いちばん上を 0 とした位置（範囲外は端に丸めてある）
    private func updateTitleVisibility(offset: CGFloat) {
        let shouldShow: Bool
        if offset <= 0 {
            // いちばん上では必ず出す
            shouldShow = true
        } else if isTitleVisible {
            // 出ている間は、いちばん上まで戻った位置を基準にして、そこから下へ動いたら隠す
            titleAnchorOffset = min(titleAnchorOffset, offset)
            shouldShow = offset - titleAnchorOffset < Self.titleToggleDistance
        } else {
            // 隠れている間は、いちばん下まで進んだ位置を基準にして、そこから上へ戻ったら出す
            titleAnchorOffset = max(titleAnchorOffset, offset)
            shouldShow = titleAnchorOffset - offset >= Self.titleToggleDistance
        }

        guard shouldShow != isTitleVisible else { return }
        // 切り替えた位置を、次の判定の基準にする
        titleAnchorOffset = offset
        withAnimation(.easeInOut(duration: 0.2)) { isTitleVisible = shouldShow }
    }

    /// 王冠アイコン（グラデーションは全アプリ共通）
    private var crownHeader: some View {
        Image(systemName: "crown.fill")
            .font(.system(size: 60))
            .foregroundStyle(
                LinearGradient(
                    colors: [.yellow.opacity(0.9), .orange.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(color: .yellow.opacity(0.4), radius: 12)
            .padding(.top, 20)
    }

    /// 今どんな広告が出ているかの説明（AdManager の実際の出し方に合わせる）
    private var adDescription: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(appStrings.purchaseAdsHeader)
                .font(.headline)
                .foregroundColor(AppColors.textPrimary)

            AdDescriptionRow(
                icon: "rectangle.bottomthird.inset.filled",
                title: appStrings.purchaseBannerAdTitle,
                detail: appStrings.purchaseBannerAdDetail
            )

            AdDescriptionRow(
                icon: "rectangle.inset.filled",
                title: appStrings.purchaseFullscreenAdTitle,
                detail: appStrings.purchaseFullscreenAdDetail
            )

            Text(appStrings.purchaseAdsNote)
                .font(.footnote)
                .foregroundColor(AppColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColors.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    /// 「購入を復元」と注意書き。
    /// 後ろの色が動くので、カードと同じ暗い板に載せて、明るい色が来ても読めるようにする
    /// （2026-12-31 ユーザー決定）
    private var restoreAndNotes: some View {
        VStack(spacing: 24) {
            // リストア（App Store審査で必須）
            Button {
                Task { _ = await purchaseManager.restorePurchases() }
            } label: {
                Text(appStrings.purchaseRestore)
                    .font(.subheadline)
                    .foregroundColor(AppColors.textSecondary)
                    .underline()
            }
            .disabled(purchaseManager.isLoading)

            // 注意事項
            Text(appStrings.purchaseNotes)
                .font(.caption)
                .foregroundColor(AppColors.textSecondary.opacity(0.8))
                // 注意書きは左寄せにする（全アプリ共通。2026-12-30 ユーザー決定）
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        // 内側の余白と角丸は「現在表示される広告」の板に合わせる
        .padding(16)
        .background(AppColors.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    /// 買い切りの購入カード
    /// 価格は StoreKit が返す表示用文字列を使う（ストアフロントごとに通貨が変わるため）
    private var purchaseCard: some View {
        PurchaseCard(
            title: appStrings.purchaseAdFree,
            price: removeAdsProduct?.displayPrice ?? appStrings.purchaseLoading,
            features: [
                appStrings.purchaseFeatureBanner,
                appStrings.purchaseFeatureFullscreen,
                appStrings.purchaseFeatureOneTime
            ],
            buttonTitle: appStrings.purchaseButton,
            purchasedTitle: appStrings.purchasePurchased,
            isPurchased: isAdFreePurchased,
            isUnavailable: removeAdsProduct == nil,
            isPurchasing: isPurchasing,
            action: purchase
        )
    }

    private func purchase() {
        guard let product = removeAdsProduct else { return }
        isPurchasing = true
        Task {
            _ = await purchaseManager.purchase(product.id)
            isPurchasing = false
            // TODO: 結果表示
        }
    }
}

/// 現在表示される広告の説明1行
struct AdDescriptionRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                // 広告の種類のアイコンは灰色にする（ほかのアプリとそろえる。2026-12-30 ユーザー決定）
                .foregroundColor(AppColors.textSecondary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.textPrimary)

                Text(detail)
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// 購入カード（商品名・価格・できること・購入ボタン）
struct PurchaseCard: View {
    let title: String
    /// 価格。商品の取得前は「読み込み中」が入る
    let price: String
    let features: [String]
    let buttonTitle: String
    let purchasedTitle: String
    let isPurchased: Bool
    /// 商品をまだ取得できていない（押せないようにする）
    let isUnavailable: Bool
    let isPurchasing: Bool
    let action: () -> Void

    private var isEnabled: Bool { !isPurchased && !isUnavailable && !isPurchasing }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 商品名と価格。長い言語でも折り返して崩れないようにする
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Text(price)
                    .font(isUnavailable ? .subheadline : .title3)
                    .fontWeight(.bold)
                    // 値段は白にする（ほかのアプリとそろえる。2026-12-30 ユーザー決定）
                    .foregroundColor(isUnavailable ? AppColors.textSecondary : AppColors.textPrimary)
            }

            // できること
            VStack(alignment: .leading, spacing: 8) {
                ForEach(features, id: \.self) { feature in
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            // メニューの王冠・購入済みのチェックと同じ黄色にする
                            .foregroundColor(.yellow)

                        Text(feature)
                            .font(.subheadline)
                            .foregroundColor(AppColors.textPrimary.opacity(0.9))
                    }
                }
            }

            // 購入ボタン
            Button(action: action) {
                Group {
                    if isPurchasing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.buttonText))
                    } else {
                        Text(isPurchased ? purchasedTitle : buttonTitle)
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .foregroundColor(isEnabled ? AppColors.buttonText : AppColors.textSecondary)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isEnabled ? AppColors.buttonPrimary : Color.gray.opacity(0.3))
                )
            }
            .disabled(!isEnabled)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColors.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AppColors.golden.opacity(0.3), lineWidth: 2)
                )
        )
    }
}

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appStrings: AppStrings

    /// アプリの表示名（Info.plistから取る）
    private var appDisplayName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? ""
    }

    /// バージョン（直書きせず Info.plist から取る）
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // 他の画面と同じ背景にする
                AnimatedGradientBackground()

                LiquidShapeView()
                    .ignoresSafeArea()
                    .opacity(0.3)

                ScrollView {
                    VStack(spacing: 24) {
                        // ホーム画面と同じアイコン（AppIcon はコードから読めないので複製した AboutIcon を使う）
                        VStack(spacing: 12) {
                            Image("AboutIcon")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .shadow(color: AppColors.primary.opacity(0.4), radius: 16)

                            Text(appDisplayName)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.textPrimary)
                                .multilineTextAlignment(.center)

                            Text(appStrings.aboutVersion(appVersion))
                                .font(.subheadline)
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding(.top, 20)

                        infoCard(icon: "info.circle.fill",
                                 title: appStrings.aboutWhatTitle,
                                 description: appStrings.aboutWhatBody)

                        infoCard(icon: "star.fill",
                                 title: appStrings.aboutFeaturesTitle,
                                 description: appStrings.aboutFeaturesBody)

                        infoCard(icon: "cpu.fill",
                                 title: appStrings.aboutTechTitle,
                                 description: appStrings.aboutTechBody)

                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle(appStrings.aboutApp)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.surface.opacity(0.9), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(AppColors.primary)
                    }
                }
            }
        }
    }

    /// テーマ色のカード
    private func infoCard(icon: String, title: String, description: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.golden],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Text(title)
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
            }

            Text(description)
                .font(.subheadline)
                .foregroundColor(AppColors.textPrimary.opacity(0.85))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.3))
        )
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppStrings.shared)
        .environmentObject(PurchaseManager.shared)
}