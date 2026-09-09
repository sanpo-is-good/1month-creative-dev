# Apple Music Rhythm Prototype

Apple Musicの曲をMusicKitで再生しながら、画面左/右のタップに対応してステレオ効果音を重ねる最小iOSプロトタイプです。

## できること

- MusicKitの利用許可をリクエスト
- Apple Musicカタログを曲名/アーティスト名で検索
- `ApplicationMusicPlayer` で選択曲を再生/一時停止
- 左タップで左寄りの低いクリック音
- 右タップで右寄りの高いクリック音
- Apple Musicを止めずに効果音を重ねて再生
- BPMを60〜220で手動設定
- `playbackTime` を基準に最寄りの拍とのズレを計算
- ±80ms = PERFECT / ±160ms = GOOD / それ以外 = MISS
- Bluetooth等の遅延を -250〜+250ms で手動補正
- LEFT / RIGHT回数とCOMBOを表示

## 構成

- `MusicService.swift`: MusicKit認証・検索・Apple Music再生
- `TapSoundEngine.swift`: AVAudioEngineによるプリロード済み左右効果音
- `GameViewModel.swift`: BPMベースの簡易判定とレイテンシ補正
- `ContentView.swift`: 曲検索・再生・左右タップUI

## 実機で動かすまで

1. `AppleMusicRhythmPrototype.xcodeproj` をXcodeで開く
2. Target > Signing & Capabilities で自分のTeamを選択
3. Bundle Identifierを自分の一意なIDに変更する
4. Apple Developerの Certificates, Identifiers & Profiles で同じBundle IDのApp IDを作成/編集する
5. App Servicesで **MusicKit** を有効化する
6. Apple Musicを利用できる実機iPhoneを選択してRunする
7. 初回起動時のApple Musicアクセスを許可する

`NSAppleMusicUsageDescription` はXcodeプロジェクト側で生成Info.plistに設定済みです。

> MusicKitのApple公式サンプルも実機での実行を案内しています。Apple Musicのカタログ再生にはApple Musicの利用条件を満たすアカウント/環境が必要です。

## 最初の確認手順

1. 曲を検索して1曲再生する
2. 曲が鳴っている状態でLEFTを連打し、左寄りの「タン」が曲の上に重なることを確認する
3. RIGHTを押し、右寄りの少し高い「カッ」が重なることを確認する
4. BPMを曲に近い値に合わせ、拍上で押した時にPERFECTが出るか確認する
5. AirPods等を使う場合はLatency offsetを調整する

## 重要: 現時点の判定方式

このプロトタイプはApple Music音源そのものを解析していません。曲ごとの譜面も持ちません。

単純に

`現在のMusicKit playbackTime -> 指定BPMの最寄り拍 -> タップとの差分`

で判定しています。

そのためテンポ変化、冒頭の無音、曲の1拍目オフセットには未対応です。次の段階では、曲ごとのBPM/beat offsetメタデータ、または権利上問題のない独自音源を使った解析を検討します。

## 権利面の設計方針

この試作ではApple Musicの音声データを取得・加工・書き出しません。MusicKitで通常再生し、その上にアプリ自身の短い効果音を鳴らします。

特定の商用楽曲専用の固定譜面を配布して厳密同期する設計は、MusicKitの利用だけで権利処理が完結するとは限らないため、製品化前に同期権等を含めた確認が必要です。

## 次に試したいこと

- 画面を見ないモード
- 左右の音声指示（LEFT / RIGHT）
- Core Hapticsによる左右フィードバック
- 歩行/加速度センサ入力
- 曲開始時にmonotonic clockを同期して判定を安定化
- 有線/本体スピーカー/AirPods別のレイテンシキャリブレーション
- BPMだけではなくbeat offsetを設定できるようにする
