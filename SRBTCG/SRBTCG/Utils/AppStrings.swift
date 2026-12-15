//
//  AppStrings.swift
//  SRBTCG
//
//  アプリ内文字列の多言語対応
//

import SwiftUI
import Combine

/// 対応言語
enum AppLanguage: String, CaseIterable {
    case ja
    case en
    case ko
    case zhCN
    
    var displayName: String {
        switch self {
        case .ja:
            return "日本語"
        case .en:
            return "English"
        case .ko:
            return "한국어"
        case .zhCN:
            return "中文(简体)"
        }
    }
    
    var ttsLocale: String {
        switch self {
        case .ja:
            return "ja-JP"
        case .en:
            return "en-US"
        case .ko:
            return "ko-KR"
        case .zhCN:
            return "zh-CN"
        }
    }
    
    var sttLocale: String {
        switch self {
        case .ja:
            return "ja_JP"
        case .en:
            return "en_US"
        case .ko:
            return "ko_KR"
        case .zhCN:
            return "zh_CN"
        }
    }
}

/// アプリ内文字列の多言語対応
class AppStrings: ObservableObject {
    static let shared = AppStrings()
    
    @Published var currentLanguage: AppLanguage = .ja
    var needsLanguageSelection = false
    
    private let prefsKey = "appLanguage"
    
    private init() {
        loadLanguage()
    }
    
    /// UserDefaultsから言語設定を読み込む
    /// 初回起動時は端末の言語設定から自動検出
    func loadLanguage() {
        if let langName = UserDefaults.standard.string(forKey: prefsKey),
           let language = AppLanguage(rawValue: langName) {
            currentLanguage = language
            return
        }
        
        // 初回起動: 端末の言語設定から自動検出
        if let detected = detectDeviceLanguage() {
            currentLanguage = detected
            saveLanguage(detected)
        } else {
            // 対応外の言語 → 選択画面を表示するフラグ
            needsLanguageSelection = true
            currentLanguage = .en // 一時的にEnglish
        }
    }
    
    /// 端末のロケールから対応言語を検出
    private func detectDeviceLanguage() -> AppLanguage? {
        let preferredLanguage = Locale.preferredLanguages.first ?? ""
        let langCode = String(preferredLanguage.prefix(2)).lowercased()
        
        switch langCode {
        case "ja":
            return .ja
        case "en":
            return .en
        case "ko":
            return .ko
        case "zh":
            return .zhCN
        default:
            return nil
        }
    }
    
    /// UserDefaultsに言語設定を保存する
    func saveLanguage(_ language: AppLanguage) {
        currentLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: prefsKey)
    }
    
    // MARK: - Localized Strings
    
    // --- MainView ---
    var instructionList: String { return get("instructionList") }
    var noSavedLists: String { return get("noSavedLists") }
    var loadError: String { return get("loadError") }
    var searchHint: String { return get("searchHint") }
    
    // --- WaveEditView ---
    var enterTitle: String { return get("enterTitle") }
    var enterInstructionText: String { return get("enterInstructionText") }
    var startingGuide: String { return get("startingGuide") }
    var startingRecording: String { return get("startingRecording") }
    func waveStart(_ wave: Int) -> String {
        get("waveStart").replacingOccurrences(of: "{wave}", with: "\(wave)")
    }
    func waveEnd(_ wave: Int) -> String {
        get("waveEnd").replacingOccurrences(of: "{wave}", with: "\(wave)")
    }
    /// 録音でカウントダウンが終わったときの読み上げ
    func waveRecordingStart(_ wave: Int) -> String {
        get("waveRecordingStart").replacingOccurrences(of: "{wave}", with: "\(wave)")
    }
    /// Waveが終わってインターバルに入るときの読み上げ
    func waveEndNext(_ wave: Int, _ next: Int) -> String {
        get("waveEndNext")
            .replacingOccurrences(of: "{wave}", with: "\(wave)")
            .replacingOccurrences(of: "{next}", with: "\(next)")
    }
    var recordingCompleted: String { return get("recordingCompleted") }
    /// 途中で止めたときの読み上げ。最後まで録れていないので「完了」とは言わない
    var recordingCancelled: String { return get("recordingCancelled") }
    var sttUnavailable: String { return get("sttUnavailable") }
    func secondLabel(_ sec: Int) -> String {
        get("secondLabel").replacingOccurrences(of: "{sec}", with: "\(sec)")
    }
    
    // --- Wave clear ---
    var clearWave: String { return get("clearWave") }
    func clearWaveConfirm(_ wave: Int) -> String {
        get("clearWaveConfirm").replacingOccurrences(of: "{wave}", with: "\(wave)")
    }
    
    // --- Progress / Countdown ---
    var playing: String { return get("playing") }
    var recording: String { return get("recording") }
    func countdownLabel(_ sec: Int) -> String {
        get("countdownLabel").replacingOccurrences(of: "{sec}", with: "\(sec)")
    }
    /// 秒数を含まないWave表記。
    /// 再生画面では秒数をプログレスリングの中央に出すので、こちらを使う
    func waveLabel(_ wave: Int) -> String {
        get("waveLabel").replacingOccurrences(of: "{wave}", with: "\(wave)")
    }
    func progressLabel(_ wave: Int, _ sec: Int) -> String {
        get("progressLabel")
            .replacingOccurrences(of: "{wave}", with: "\(wave)")
            .replacingOccurrences(of: "{sec}", with: "\(sec)")
    }
    func intervalLabel(_ sec: Int) -> String {
        get("intervalLabel").replacingOccurrences(of: "{sec}", with: "\(sec)")
    }
    
    // --- Delete confirmation ---
    var deleteConfirmTitle: String { return get("deleteConfirmTitle") }
    func deleteConfirmMessage(_ count: Int) -> String {
        get("deleteConfirmMessage").replacingOccurrences(of: "{count}", with: "\(count)")
    }
    var cancel: String { return get("cancel") }
    var delete: String { return get("delete") }
    
    // --- List copy ---
    var duplicate: String { return get("duplicate") }
    
    // --- Export / Import ---
    var dataManagement: String { return get("dataManagement") }
    var exportData: String { return get("exportData") }
    var importData: String { return get("importData") }
    var exportSuccess: String { return get("exportSuccess") }
    func importSuccess(_ count: Int) -> String {
        get("importSuccess").replacingOccurrences(of: "{count}", with: "\(count)")
    }
    var importError: String { return get("importError") }
    var noDataToExport: String { return get("noDataToExport") }
    func importConfirm(_ count: Int) -> String {
        get("importConfirm").replacingOccurrences(of: "{count}", with: "\(count)")
    }
    
    // --- SettingsView ---
    var settings: String { return get("settings") }
    var languageSetting: String { return get("languageSetting") }
    var aboutApp: String { return get("aboutApp") }
    /// 設定画面のフッターに出す、非公式アプリである旨の注記
    var unofficialNotice: String { return get("unofficialNotice") }
    
    // --- Stop confirmation ---
    var stopPlaybackTitle: String { return get("stopPlaybackTitle") }
    var stopPlaybackMessage: String { return get("stopPlaybackMessage") }
    var stopPlayback: String { return get("stopPlayback") }
    var stopRecordingTitle: String { return get("stopRecordingTitle") }
    var stopRecordingMessage: String { return get("stopRecordingMessage") }
    var stopRecording: String { return get("stopRecording") }
    
    // --- Tab / Home ---
    var tabBigRun: String { return get("tabBigRun") }
    var tabSalmonRun: String { return get("tabSalmonRun") }
    var bigRunContestHeader: String { return get("bigRunContestHeader") }
    var salmonRunGuideHeader: String { return get("salmonRunGuideHeader") }
    
    // --- SalmonRunGuideView ---
    var hazardLevel: String { return get("hazardLevel") }
    var hazardLow: String { return get("hazardLow") }
    var hazardMid: String { return get("hazardMid") }
    var hazardHigh: String { return get("hazardHigh") }
    var hazardMax: String { return get("hazardMax") }
    var srGuideNote: String { return get("srGuideNote") }
    var srGuideLanding: String { return get("srGuideLanding") }
    var startPlayback: String { return get("startPlayback") }
    var spawnDirectionChange: String { return get("spawnDirectionChange") }
    var thirtySecondsLeft: String { return get("thirtySecondsLeft") }
    var finalSpawn: String { return get("finalSpawn") }
    var waveClear: String { return get("waveClear") }
    var allClear: String { return get("allClear") }
    
    // --- Recording UI ---
    var tapWhenLanding: String { return get("tapWhenLanding") }
    
    // --- PlaybackView ---
    var playbackTitle: String { return get("playbackTitle") }
    
    // --- Purchase ---
    var purchaseTitle: String { return get("purchaseTitle") }
    var purchaseSTTExport: String { return get("purchaseSTTExport") }
    var purchaseAdFree: String { return get("purchaseAdFree") }
    var purchasePremiumBundle: String { return get("purchasePremiumBundle") }
    var purchaseRestore: String { return get("purchaseRestore") }
    var purchaseSuccess: String { return get("purchaseSuccess") }
    var purchaseError: String { return get("purchaseError") }
    var purchaseCancelled: String { return get("purchaseCancelled") }
    var purchaseAlreadyOwned: String { return get("purchaseAlreadyOwned") }
    var purchaseRestoreSuccess: String { return get("purchaseRestoreSuccess") }
    var purchaseRestoreNotFound: String { return get("purchaseRestoreNotFound") }

    // --- PurchaseView（購入画面） ---
    var purchaseAdsHeader: String { return get("purchaseAdsHeader") }
    var purchaseBannerAdTitle: String { return get("purchaseBannerAdTitle") }
    var purchaseBannerAdDetail: String { return get("purchaseBannerAdDetail") }
    var purchaseFullscreenAdTitle: String { return get("purchaseFullscreenAdTitle") }
    var purchaseFullscreenAdDetail: String { return get("purchaseFullscreenAdDetail") }
    var purchaseAdsNote: String { return get("purchaseAdsNote") }
    var purchaseFeatureBanner: String { return get("purchaseFeatureBanner") }
    var purchaseFeatureFullscreen: String { return get("purchaseFeatureFullscreen") }
    var purchaseFeatureOneTime: String { return get("purchaseFeatureOneTime") }
    var purchaseLoading: String { return get("purchaseLoading") }
    var purchaseButton: String { return get("purchaseButton") }
    var purchasePurchased: String { return get("purchasePurchased") }
    var purchaseNotes: String { return get("purchaseNotes") }

    // --- AboutView（アプリについて） ---
    func aboutVersion(_ version: String) -> String {
        get("aboutVersion").replacingOccurrences(of: "{version}", with: version)
    }
    var aboutWhatTitle: String { return get("aboutWhatTitle") }
    var aboutWhatBody: String { return get("aboutWhatBody") }
    var aboutFeaturesTitle: String { return get("aboutFeaturesTitle") }
    var aboutFeaturesBody: String { return get("aboutFeaturesBody") }
    var aboutTechTitle: String { return get("aboutTechTitle") }
    var aboutTechBody: String { return get("aboutTechBody") }
    
    // MARK: - Private Methods
    
    private func get(_ key: String) -> String {
        strings[currentLanguage]?[key] ?? strings[.ja]?[key] ?? "Missing: \(key)"
    }
    
    // MARK: - String Data
    
    private let strings: [AppLanguage: [String: String]] = [
        .ja: [
            "instructionList": "指示リスト",
            "noSavedLists": "保存されたリストはありません。\n[＋]ボタンをタップして追加してください。",
            "loadError": "リストの読み込みに失敗しました",
            "searchHint": "リストを検索...",
            "enterTitle": "タイトルを入力してください。",
            "enterInstructionText": "指示テキストを入力してください。",
            "startingGuide": "ガイドをスタートします",
            "startingRecording": "録音をスタートします",
            "waveStart": "Wave {wave} 開始",
            "waveEnd": "Wave {wave} 終了",
            "waveRecordingStart": "Wave {wave} の録音を開始します",
            "waveEndNext": "Wave {wave} 終了です。次は Wave {next}",
            "recordingCompleted": "録音が完了しました",
            "recordingCancelled": "録音を中止しました",
            "sttUnavailable": "音声認識を利用できません。マイクの権限を確認してください。",
            "secondLabel": "{sec} 秒",
            "clearWave": "クリア",
            "clearWaveConfirm": "Wave {wave} のテキストをすべて削除しますか？",
            "playing": "再生中",
            "recording": "録音中",
            "countdownLabel": "開始まで {sec}秒",
            "progressLabel": "Wave {wave} - {sec}秒",
            "waveLabel": "Wave {wave}",
            "intervalLabel": "インターバル {sec}秒",
            "deleteConfirmTitle": "削除確認",
            "deleteConfirmMessage": "選択した{count}件のリストを削除しますか？",
            "cancel": "キャンセル",
            "delete": "削除",
            "duplicate": "複製",
            "dataManagement": "データ管理",
            "exportData": "データをエクスポート",
            "importData": "データをインポート",
            "exportSuccess": "エクスポートが完了しました",
            "importSuccess": "{count}件のリストをインポートしました",
            "importError": "インポートに失敗しました",
            "noDataToExport": "エクスポートするデータがありません",
            "importConfirm": "{count}件のリストをインポートしますか？",
            "settings": "設定",
            "languageSetting": "言語設定",
            "aboutApp": "アプリについて",
            "unofficialNotice": "※当アプリは非公式アプリであり、任天堂株式会社とは一切関係ありません。",
            "purchaseAdsHeader": "現在表示される広告",
            "purchaseBannerAdTitle": "バナー広告",
            "purchaseBannerAdDetail": "各タブの画面の下部に表示されます",
            "purchaseFullscreenAdTitle": "全画面広告",
            "purchaseFullscreenAdDetail": "アプリの起動時またはアプリに戻ったときに、1日1回まで表示されます（インストール後3回目の起動までは表示されません）",
            "purchaseAdsNote": "購入すると、これらの広告がすべて表示されなくなります。音声での記録・読み上げなどの機能は購入の有無にかかわらずすべてお使いいただけます。",
            "purchaseFeatureBanner": "バナー広告を非表示",
            "purchaseFeatureFullscreen": "全画面広告を非表示",
            "purchaseFeatureOneTime": "買い切り・追加課金なし",
            "purchaseLoading": "読み込み中",
            "purchaseButton": "購入する",
            "purchasePurchased": "購入済み",
            "purchaseNotes": "• 買い切りです。自動更新はされません\n• 機種変更や再インストール時は「購入を復元」から復元できます\n• 返金はAppleの規定に従います",
            "aboutVersion": "バージョン {version}",
            "aboutWhatTitle": "どんなアプリか",
            "aboutWhatBody": "サーモンランのバイトチームコンテストで使う、Wave ごとの指示を声で記録して、実戦と同じタイミングで読み上げるアプリです。記録した内容はこの端末の中に保存されます。",
            "aboutFeaturesTitle": "主な機能",
            "aboutFeaturesBody": "• Wave 1〜5 の指示を話すだけで文字にして記録\n• 記録した指示を、カウントダウンに合わせて Wave ごとに読み上げ\n• キケン度に合わせて、湧き方向が変わるタイミングをアナウンス\n• 立ち回りやオオモノの倒し方などの TIPS\n• 日本語・英語・韓国語・中国語（簡体字）に対応",
            "aboutTechTitle": "技術スタック",
            "aboutTechBody": "• SwiftUI\n• Speech（音声認識）\n• AVFoundation（音声読み上げ）\n• StoreKit 2\n• Google Mobile Ads SDK\n• App Tracking Transparency",
            "stopPlaybackTitle": "再生停止",
            "stopPlaybackMessage": "再生を停止しますか？\n停止すると最初からやり直しになります。",
            "stopPlayback": "停止する",
            "stopRecordingTitle": "録音停止",
            "stopRecordingMessage": "録音を停止しますか？\n停止すると最初からやり直しになります。",
            "stopRecording": "停止する",
            "tabBigRun": "バチコン",
            "tabSalmonRun": "ビッグラン/通常",
            "bigRunContestHeader": "バイトチームコンテスト",
            "salmonRunGuideHeader": "ビッグラン/通常",
            "hazardLevel": "キケン度",
            "hazardLow": "~199%",
            "hazardMid": "200~299%",
            "hazardHigh": "300~332%",
            "hazardMax": "MAX (333%)",
            "srGuideNote": "でんせつ以上を前提としたタイミングガイドです",
            "srGuideLanding": "地面に着地したタイミングで再生を開始してください",
            "startPlayback": "着地時に ▶ を再度タップで再生開始",
            "tapWhenLanding": "着地時に ▶ を再度タップで録音開始",
            "spawnDirectionChange": "湧き方向変更！",
            "thirtySecondsLeft": "残り30秒",
            "finalSpawn": "最終湧き",
            "waveClear": "Wave クリア！",
            "allClear": "全クリア！おつかれ！",
            "playbackTitle": "再生",
            "purchaseTitle": "アプリ内購入",
            "purchaseSTTExport": "STT+Export機能",
            "purchaseAdFree": "すべての広告表示を除去",
            "purchasePremiumBundle": "プレミアムバンドル",
            "purchaseRestore": "購入を復元",
            "purchaseSuccess": "購入が完了しました",
            "purchaseError": "購入処理中にエラーが発生しました",
            "purchaseCancelled": "購入がキャンセルされました",
            "purchaseAlreadyOwned": "既に購入済みです",
            "purchaseRestoreSuccess": "購入履歴を復元しました",
            "purchaseRestoreNotFound": "復元できる購入履歴が見つかりませんでした"
        ],
        .en: [
            "instructionList": "Instruction List",
            "noSavedLists": "No saved lists.\nTap [+] to add one.",
            "loadError": "Failed to load lists",
            "searchHint": "Search lists...",
            "enterTitle": "Enter title",
            "enterInstructionText": "Enter instruction text",
            "startingGuide": "Starting guide",
            "startingRecording": "Starting recording",
            "waveStart": "Wave {wave} Start",
            "waveEnd": "Wave {wave} End",
            "waveRecordingStart": "Starting recording for Wave {wave}",
            "waveEndNext": "Wave {wave} finished. Next is Wave {next}",
            "recordingCompleted": "Recording completed",
            "recordingCancelled": "Recording stopped",
            "sttUnavailable": "Speech recognition unavailable. Check microphone permissions.",
            "secondLabel": "{sec} sec",
            "clearWave": "Clear",
            "clearWaveConfirm": "Delete all text from Wave {wave}?",
            "playing": "Playing",
            "recording": "Recording",
            "countdownLabel": "Starting in {sec}",
            "progressLabel": "Wave {wave} - {sec}s",
            "waveLabel": "Wave {wave}",
            "intervalLabel": "Interval {sec}s",
            "deleteConfirmTitle": "Delete Confirmation",
            "deleteConfirmMessage": "Delete {count} selected list(s)?",
            "cancel": "Cancel",
            "delete": "Delete",
            "duplicate": "Duplicate",
            "dataManagement": "Data Management",
            "exportData": "Export Data",
            "importData": "Import Data",
            "exportSuccess": "Export completed",
            "importSuccess": "Imported {count} list(s)",
            "importError": "Import failed",
            "noDataToExport": "No data to export",
            "importConfirm": "Import {count} list(s)?",
            "settings": "Settings",
            "languageSetting": "Language",
            "aboutApp": "About",
            "unofficialNotice": "※This is an unofficial app and is not affiliated with Nintendo Co., Ltd. in any way.",
            "purchaseAdsHeader": "Ads currently shown",
            "purchaseBannerAdTitle": "Banner ads",
            "purchaseBannerAdDetail": "Shown at the bottom of each tab's screen",
            "purchaseFullscreenAdTitle": "Full-screen ads",
            "purchaseFullscreenAdDetail": "Shown at most once a day when you launch or return to the app (not shown during your first 3 launches)",
            "purchaseAdsNote": "Purchasing removes all of these ads. All features, including voice recording and read-aloud, are available whether or not you purchase.",
            "purchaseFeatureBanner": "Hide banner ads",
            "purchaseFeatureFullscreen": "Hide full-screen ads",
            "purchaseFeatureOneTime": "One-time purchase, no extra charges",
            "purchaseLoading": "Loading",
            "purchaseButton": "Purchase",
            "purchasePurchased": "Purchased",
            "purchaseNotes": "• This is a one-time purchase and does not renew\n• After changing devices or reinstalling, use \"Restore Purchases\"\n• Refunds follow Apple's policies",
            "aboutVersion": "Version {version}",
            "aboutWhatTitle": "What this app does",
            "aboutWhatBody": "Record your per-Wave callouts for the Big Run Contest by voice, and have them read aloud with the same timing as a real match. Your records are stored only on this device.",
            "aboutFeaturesTitle": "Key features",
            "aboutFeaturesBody": "• Speak your Wave 1–5 callouts and save them as text\n• Read your callouts aloud Wave by Wave, in sync with the countdown\n• Announce when the spawn direction changes, based on the Hazard Level\n• TIPS on positioning and taking down Boss Salmonids\n• Japanese, English, Korean, and Simplified Chinese",
            "aboutTechTitle": "Tech stack",
            "aboutTechBody": "• SwiftUI\n• Speech (speech recognition)\n• AVFoundation (text-to-speech)\n• StoreKit 2\n• Google Mobile Ads SDK\n• App Tracking Transparency",
            "stopPlaybackTitle": "Stop Playback",
            "stopPlaybackMessage": "Stop playback?\nYou'll need to start over.",
            "stopPlayback": "Stop",
            "stopRecordingTitle": "Stop Recording",
            "stopRecordingMessage": "Stop recording?\nYou'll need to start over.",
            "stopRecording": "Stop",
            "tabBigRun": "Contest",
            "tabSalmonRun": "Big Run/Normal",
            "bigRunContestHeader": "Big Run Contest",
            "salmonRunGuideHeader": "Big Run/Normal",
            "hazardLevel": "Hazard Level",
            "hazardLow": "~199%",
            "hazardMid": "200~299%",
            "hazardHigh": "300~332%",
            "hazardMax": "MAX (333%)",
            "srGuideNote": "Timing guide for Profreshional+",
            "srGuideLanding": "Start playback when landing",
            "startPlayback": "Tap ▶ again when landing",
            "tapWhenLanding": "Tap ▶ again when landing to record",
            "spawnDirectionChange": "Spawn direction change!",
            "thirtySecondsLeft": "30 seconds left",
            "finalSpawn": "Final spawn",
            "waveClear": "Wave Clear!",
            "allClear": "All Clear! Great job!",
            "playbackTitle": "Playback",
            "purchaseTitle": "In-App Purchase",
            "purchaseSTTExport": "STT+Export Features",
            "purchaseAdFree": "Remove Ads",
            "purchasePremiumBundle": "Premium Bundle",
            "purchaseRestore": "Restore Purchases",
            "purchaseSuccess": "Purchase completed",
            "purchaseError": "Purchase error occurred",
            "purchaseCancelled": "Purchase cancelled",
            "purchaseAlreadyOwned": "Already purchased",
            "purchaseRestoreSuccess": "Purchases restored",
            "purchaseRestoreNotFound": "No purchases to restore"
        ],
        .ko: [
            "instructionList": "지시 목록",
            "noSavedLists": "저장된 목록이 없습니다.\n[+]를 탭하여 추가하세요.",
            "loadError": "목록 불러오기 실패",
            "searchHint": "목록 검색...",
            "enterTitle": "제목 입력",
            "enterInstructionText": "지시 텍스트 입력",
            "startingGuide": "가이드 시작",
            "startingRecording": "녹음 시작",
            "waveStart": "웨이브 {wave} 시작",
            "waveEnd": "웨이브 {wave} 종료",
            "waveRecordingStart": "웨이브 {wave} 녹음을 시작합니다",
            "waveEndNext": "웨이브 {wave} 종료입니다. 다음은 웨이브 {next}",
            "recordingCompleted": "녹음 완료",
            "recordingCancelled": "녹음 중지",
            "sttUnavailable": "음성 인식을 사용할 수 없습니다. 마이크 권한을 확인하세요.",
            "secondLabel": "{sec}초",
            "clearWave": "지우기",
            "clearWaveConfirm": "웨이브 {wave}의 모든 텍스트를 삭제하시겠습니까?",
            "playing": "재생 중",
            "recording": "녹음 중",
            "countdownLabel": "{sec}초 후 시작",
            "progressLabel": "웨이브 {wave} - {sec}초",
            "waveLabel": "웨이브 {wave}",
            "intervalLabel": "휴식 {sec}초",
            "deleteConfirmTitle": "삭제 확인",
            "deleteConfirmMessage": "선택한 {count}개 목록을 삭제하시겠습니까?",
            "cancel": "취소",
            "delete": "삭제",
            "duplicate": "복제",
            "dataManagement": "데이터 관리",
            "exportData": "데이터 내보내기",
            "importData": "데이터 가져오기",
            "exportSuccess": "내보내기 완료",
            "importSuccess": "{count}개 목록 가져오기 완료",
            "importError": "가져오기 실패",
            "noDataToExport": "내보낼 데이터가 없습니다",
            "importConfirm": "{count}개 목록을 가져오시겠습니까?",
            "settings": "설정",
            "languageSetting": "언어",
            "aboutApp": "정보",
            "unofficialNotice": "※본 앱은 비공식 앱이며, 닌텐도 주식회사와는 일절 관계가 없습니다.",
            "purchaseAdsHeader": "현재 표시되는 광고",
            "purchaseBannerAdTitle": "배너 광고",
            "purchaseBannerAdDetail": "각 탭 화면 하단에 표시됩니다",
            "purchaseFullscreenAdTitle": "전체 화면 광고",
            "purchaseFullscreenAdDetail": "앱을 실행하거나 앱으로 돌아올 때 하루 최대 1회 표시됩니다 (설치 후 3번째 실행까지는 표시되지 않습니다)",
            "purchaseAdsNote": "구매하면 이 광고가 모두 표시되지 않습니다. 음성 기록・읽기 등 모든 기능은 구매 여부와 관계없이 이용할 수 있습니다.",
            "purchaseFeatureBanner": "배너 광고 숨기기",
            "purchaseFeatureFullscreen": "전체 화면 광고 숨기기",
            "purchaseFeatureOneTime": "1회 구매・추가 결제 없음",
            "purchaseLoading": "불러오는 중",
            "purchaseButton": "구매하기",
            "purchasePurchased": "구매 완료",
            "purchaseNotes": "• 1회 구매이며 자동 갱신되지 않습니다\n• 기기 변경이나 재설치 시 '구매 복원'으로 복원할 수 있습니다\n• 환불은 Apple의 규정을 따릅니다",
            "aboutVersion": "버전 {version}",
            "aboutWhatTitle": "어떤 앱인가요",
            "aboutWhatBody": "빅런 콘테스트에서 쓰는 Wave별 지시를 음성으로 기록하고, 실전과 같은 타이밍에 읽어 주는 앱입니다. 기록한 내용은 이 기기 안에만 저장됩니다.",
            "aboutFeaturesTitle": "주요 기능",
            "aboutFeaturesBody": "• Wave 1~5의 지시를 말하기만 하면 텍스트로 기록\n• 기록한 지시를 카운트다운에 맞춰 Wave별로 읽기\n• 위험도에 맞춰 스폰 방향이 바뀌는 타이밍을 안내\n• 움직임과 거물 연어 처치법 등의 TIPS\n• 일본어・영어・한국어・중국어(간체) 지원",
            "aboutTechTitle": "기술 스택",
            "aboutTechBody": "• SwiftUI\n• Speech (음성 인식)\n• AVFoundation (음성 읽기)\n• StoreKit 2\n• Google Mobile Ads SDK\n• App Tracking Transparency",
            "stopPlaybackTitle": "재생 중지",
            "stopPlaybackMessage": "재생을 중지하시겠습니까?\n처음부터 다시 시작해야 합니다.",
            "stopPlayback": "중지",
            "stopRecordingTitle": "녹음 중지",
            "stopRecordingMessage": "녹음을 중지하시겠습니까?\n처음부터 다시 시작해야 합니다.",
            "stopRecording": "중지",
            "tabBigRun": "콘테스트",
            "tabSalmonRun": "빅런/일반",
            "bigRunContestHeader": "빅런 콘테스트",
            "salmonRunGuideHeader": "빅런/일반",
            "hazardLevel": "위험도",
            "hazardLow": "~199%",
            "hazardMid": "200~299%",
            "hazardHigh": "300~332%",
            "hazardMax": "MAX (333%)",
            "srGuideNote": "전설 이상 기준 타이밍 가이드",
            "srGuideLanding": "착지 시 재생 시작",
            "startPlayback": "착지 시 ▶ 다시 탭",
            "tapWhenLanding": "착지 시 ▶ 다시 탭하여 녹음 시작",
            "spawnDirectionChange": "스폰 방향 변경!",
            "thirtySecondsLeft": "30초 남음",
            "finalSpawn": "마지막 스폰",
            "waveClear": "웨이브 클리어!",
            "allClear": "올 클리어! 수고하셨습니다!",
            "playbackTitle": "재생",
            "purchaseTitle": "인앱 구매",
            "purchaseSTTExport": "STT+내보내기 기능",
            "purchaseAdFree": "광고 제거",
            "purchasePremiumBundle": "프리미엄 번들",
            "purchaseRestore": "구매 복원",
            "purchaseSuccess": "구매 완료",
            "purchaseError": "구매 오류 발생",
            "purchaseCancelled": "구매 취소됨",
            "purchaseAlreadyOwned": "이미 구매함",
            "purchaseRestoreSuccess": "구매 복원 완료",
            "purchaseRestoreNotFound": "복원할 구매 내역이 없습니다"
        ],
        .zhCN: [
            "instructionList": "指示列表",
            "noSavedLists": "没有保存的列表。\n点击[+]添加。",
            "loadError": "加载列表失败",
            "searchHint": "搜索列表...",
            "enterTitle": "输入标题",
            "enterInstructionText": "输入指示文本",
            "startingGuide": "开始指导",
            "startingRecording": "开始录音",
            "waveStart": "第{wave}波开始",
            "waveEnd": "第{wave}波结束",
            "waveRecordingStart": "开始录制第{wave}波",
            "waveEndNext": "第{wave}波结束。接下来是第{next}波",
            "recordingCompleted": "录音完成",
            "recordingCancelled": "录音已停止",
            "sttUnavailable": "语音识别不可用。请检查麦克风权限。",
            "secondLabel": "{sec}秒",
            "clearWave": "清除",
            "clearWaveConfirm": "删除第{wave}波的所有文本？",
            "playing": "播放中",
            "recording": "录音中",
            "countdownLabel": "{sec}秒后开始",
            "progressLabel": "第{wave}波 - {sec}秒",
            "waveLabel": "第{wave}波",
            "intervalLabel": "间隔{sec}秒",
            "deleteConfirmTitle": "删除确认",
            "deleteConfirmMessage": "删除选中的{count}个列表？",
            "cancel": "取消",
            "delete": "删除",
            "duplicate": "复制",
            "dataManagement": "数据管理",
            "exportData": "导出数据",
            "importData": "导入数据",
            "exportSuccess": "导出完成",
            "importSuccess": "导入{count}个列表",
            "importError": "导入失败",
            "noDataToExport": "没有可导出的数据",
            "importConfirm": "导入{count}个列表？",
            "settings": "设置",
            "languageSetting": "语言",
            "aboutApp": "关于",
            "unofficialNotice": "※本应用为非官方应用，与任天堂株式会社无任何关系。",
            "purchaseAdsHeader": "当前显示的广告",
            "purchaseBannerAdTitle": "横幅广告",
            "purchaseBannerAdDetail": "显示在各标签页画面的底部",
            "purchaseFullscreenAdTitle": "全屏广告",
            "purchaseFullscreenAdDetail": "在启动应用或返回应用时显示，每天最多1次（安装后前3次启动不显示）",
            "purchaseAdsNote": "购买后，这些广告将全部不再显示。语音记录、朗读等所有功能，无论是否购买均可使用。",
            "purchaseFeatureBanner": "隐藏横幅广告",
            "purchaseFeatureFullscreen": "隐藏全屏广告",
            "purchaseFeatureOneTime": "一次性购买・无额外费用",
            "purchaseLoading": "加载中",
            "purchaseButton": "购买",
            "purchasePurchased": "已购买",
            "purchaseNotes": "• 一次性购买，不会自动续订\n• 更换设备或重新安装后，可通过“恢复购买”恢复\n• 退款遵循 Apple 的规定",
            "aboutVersion": "版本 {version}",
            "aboutWhatTitle": "这是什么应用",
            "aboutWhatBody": "用语音记录大型鲑鱼跑竞赛中每个 Wave 的指示，并按与实战相同的时机朗读出来。记录的内容仅保存在本设备中。",
            "aboutFeaturesTitle": "主要功能",
            "aboutFeaturesBody": "• 说出 Wave 1~5 的指示即可转为文字记录\n• 按倒计时逐个 Wave 朗读记录的指示\n• 根据危险等级播报刷新方向变化的时机\n• 站位与头目鲑鱼打法等 TIPS\n• 支持日语、英语、韩语、简体中文",
            "aboutTechTitle": "技术栈",
            "aboutTechBody": "• SwiftUI\n• Speech（语音识别）\n• AVFoundation（语音朗读）\n• StoreKit 2\n• Google Mobile Ads SDK\n• App Tracking Transparency",
            "stopPlaybackTitle": "停止播放",
            "stopPlaybackMessage": "停止播放？\n需要从头开始。",
            "stopPlayback": "停止",
            "stopRecordingTitle": "停止录音",
            "stopRecordingMessage": "停止录音？\n需要从头开始。",
            "stopRecording": "停止",
            "tabBigRun": "竞赛",
            "tabSalmonRun": "大型鲑鱼跑/普通",
            "bigRunContestHeader": "大型鲑鱼跑竞赛",
            "salmonRunGuideHeader": "大型鲑鱼跑/普通",
            "hazardLevel": "危险等级",
            "hazardLow": "~199%",
            "hazardMid": "200~299%",
            "hazardHigh": "300~332%",
            "hazardMax": "MAX (333%)",
            "srGuideNote": "传说以上等级时机指南",
            "srGuideLanding": "着陆时开始播放",
            "startPlayback": "着陆时再次点击▶",
            "tapWhenLanding": "着陆时再次点击▶开始录音",
            "spawnDirectionChange": "刷新方向改变！",
            "thirtySecondsLeft": "剩余30秒",
            "finalSpawn": "最后刷新",
            "waveClear": "过关！",
            "allClear": "全部通关！辛苦了！",
            "playbackTitle": "播放",
            "purchaseTitle": "应用内购买",
            "purchaseSTTExport": "STT+导出功能",
            "purchaseAdFree": "去除广告",
            "purchasePremiumBundle": "高级套装",
            "purchaseRestore": "恢复购买",
            "purchaseSuccess": "购买完成",
            "purchaseError": "购买出错",
            "purchaseCancelled": "购买已取消",
            "purchaseAlreadyOwned": "已购买",
            "purchaseRestoreSuccess": "购买恢复成功",
            "purchaseRestoreNotFound": "没有可恢复的购买"
        ]
    ]
}