---
title: よく寄せられる質問
---

よくある質問をいくつか紹介します。

## ウェブ

### Webバージョンをインストールするにはどうすればいいですか?

タイトルバーにあるインストールボタンをクリックして、Web版をインストールすることができます。その後、このアプリをオフラインで使用できます。

### Brave で Butterfly が読み込まれない

「指紋認証をブロックする」シールドを攻撃的に設定したユーザーは、単に「標準」または「指紋認証をブロック」に変更する必要があります。アドレスバーのシールドアイコンをクリックして設定を変更します。ブラウザを最新バージョンに更新してみてください。

## モバイル

### Sペンが認識されない

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

現在の動作と回避策については[スタイラスペンのサポート](/docs/v2/stylus-support/)をご覧ください。

フラッターフレームワークで提供される入力を使っています。この問題の進捗は [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846) で確認できます。

### Butterfly の動作が遅い

Butterfly は更新のたびに最適化していますが、お使いのデバイスが原因のこともあります。

1. まず、デバイスの省電力モードをオフにします。
2. 次に、対応している場合は画面のリフレッシュレートを最大値に設定します。

画面の更新が速くなり、Butterfly の操作がより滑らかになります。

解決しない場合は、Matrix（推奨）、Discord、GitHub のいずれかでお気軽にご報告ください。

### バックグラウンドで Butterfly が再起動する

Butterfly のバッテリー最適化を無効にします。  
バッテリー最適化は、アプリのバックグラウンド動作を制限して消費電力を抑えます。

Samsung などの一部のメーカーは、頻繁に停止したり端末を過熱させたりするアプリの電力使用を厳しく制限することがあります。

Butterfly のバッテリー最適化を無効にする方法がわからない場合は、[Dont kill my app!](https://dontkillmyapp.com/) を参考にしてください。

### iOS のサポート

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly の iOS 版はプレビュー版として公開されています。[こちら](https://butterfly.linwood.dev/downloads/ios)からダウンロードできます。 App Store で公開していない理由は[こちら](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878)をご覧ください。

## デスクトップ

### スタイルの入力が認識されません

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

現在の動作、設定、関連する課題へのリンクについては[スタイラスペンのサポート](/docs/v2/stylus-support/)をご覧ください。

フラッターフレームワークで提供される入力を使っています。この問題の進捗は次の課題で確認できます。
Linux 版 [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

これらの問題は少し古いです。ウェブバージョンは今のところ正常に動作するはずです。
