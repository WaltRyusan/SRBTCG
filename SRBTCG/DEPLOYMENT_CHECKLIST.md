# 🚀 デプロイメントチェックリスト

## 📱 実機テスト項目

### 基本機能テスト
- [ ] アプリ起動確認
- [ ] 言語選択画面の表示
- [ ] タブナビゲーションの動作
- [ ] リスト作成・編集・削除
- [ ] Wave間の移動

### STT（音声認識）テスト
- [ ] マイク権限の要求
- [ ] 音声認識の開始・停止
- [ ] 認識結果の表示
- [ ] 各言語での認識精度

### TTS（音声合成）テスト
- [ ] 再生開始・停止
- [ ] カウントダウン音声
- [ ] Wave切り替え音声
- [ ] インターバル音声

### 課金機能テスト
- [ ] 商品リストの表示
- [ ] 購入フローの完了
- [ ] 購入復元機能
- [ ] Sandbox環境での動作

### データ管理テスト
- [ ] JSONエクスポート
- [ ] JSONインポート
- [ ] データの永続化

## 🛠️ 必要な設定

### Apple Developer Portal
1. **App ID作成**
   - Bundle ID: `com.ryusan.SRBTCG`
   - Capabilities:
     - In-App Purchase
     - Push Notifications (将来用)

2. **Provisioning Profile作成**
   - Development用
   - Distribution用

### App Store Connect
1. **アプリ情報**
   - アプリ名: バチコン
   - カテゴリ: ゲーム/ユーティリティ
   - 対象年齢: 4+

2. **In-App Purchase設定**
   ```
   商品ID: com.ryusan.SRBTCG.sttexport（旧 stt_export は削除済み）
   名前: STT+Export機能
   価格: Tier 1 (¥160)
   
   商品ID: com.ryusan.SRBTCG.removeads（旧 ad_free は削除済み）
   名前: すべての広告表示を除去
   価格: ¥300
   
   商品ID: com.ryusan.SRBTCG.bundle（旧 premium_bundle は削除済み）
   名前: プレミアムバンドル
   価格: Tier 3 (¥400)
   ```

3. **スクリーンショット準備**
   - iPhone 6.5インチ
   - iPhone 5.5インチ
   - iPad Pro 12.9インチ

## 📝 提出前チェック

### コードレビュー
- [ ] 不要なログ出力の削除
- [ ] APIキーのハードコーディング確認
- [ ] プライバシー関連の権限説明文確認

### パフォーマンス
- [ ] メモリリーク確認（Instruments）
- [ ] 起動時間測定
- [ ] バッテリー消費確認

### UI/UX
- [ ] ダークモード対応確認
- [ ] アクセシビリティ対応
- [ ] 各デバイスサイズでのレイアウト確認

## 🚨 重要な注意事項

1. **AdMob設定**
   - 本番用のApp IDに変更必要
   - テスト広告IDから本番IDへの切り替え

2. **証明書管理**
   - Distributionプロファイルの有効期限確認
   - Push証明書の準備（将来用）

3. **審査対策**
   - マイク使用理由の明確化
   - 課金項目の詳細説明
   - テストアカウント情報の提供

## 📊 リリース後のモニタリング

- [ ] Crashlyticsの設定
- [ ] Analytics設定
- [ ] ユーザーレビューの監視
- [ ] 売上データの確認