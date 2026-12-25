---
title: 常見問題
---

以下是一些常見問題。

## 網頁版

### 如何安裝網頁版？

按一下標題列的安裝按鈕即可安裝網頁版。安裝後即可離線使用。

### Butterfly 無法在 Brave 中載入

如果您在 Brave 防護設定中將「封鎖數位指紋追蹤」設為「積極」，請改為「標準」或一般的「封鎖數位指紋追蹤」。按一下網址列中的盾牌圖示即可變更設定。請嘗試將瀏覽器更新至最新版本。

## 行動裝置

### 無法辨識 S Pen

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

目前的運作方式和替代方案請參閱[觸控筆支援](/docs/v2/stylus-support/)。

我使用的是 Flutter 框架提供的輸入功能。您可以在 [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846) 追蹤進度。

### Butterfly 執行緩慢

Butterfly 每次更新都會進行最佳化，但有時問題可能出在裝置上。

1. 首先，關閉裝置的省電模式。
2. 接著，若裝置支援，請將螢幕更新率調至最高。

這能讓 Butterfly 更快更新畫面，操作反應更靈敏。

若以上步驟無效，歡迎在 Matrix（建議）、Discord 或 GitHub 回報問題。

### Butterfly 在背景重新啟動

關閉 Butterfly 的電池最佳化。  
為了省電，電池最佳化會限制應用程式在背景正常執行。

三星等品牌通常會嚴格限制經常當機或導致裝置過熱的應用程式耗電。

若要瞭解如何為 Butterfly 關閉電池最佳化，請參閱 [Don’t kill my app!](https://dontkillmyapp.com/)。

### iOS 支援

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly 已推出 iOS 預覽版。按[這裡](https://butterfly.linwood.dev/downloads/ios)下載。請參閱[這裡](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878)，瞭解為何尚未在 App Store 上架。

## 電腦

### 無法辨識觸控筆輸入

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

目前的運作方式、設定和問題連結請參閱[觸控筆支援](/docs/v2/stylus-support/)。

我使用的是 Flutter 框架提供的輸入功能。可在下列議題追蹤進度：
Linux：[flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

這些問題已提出一段時間了。目前網頁版應可正常運作。
