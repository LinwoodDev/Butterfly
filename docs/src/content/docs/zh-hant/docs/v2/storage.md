---
title: 儲存空間
sidebar_position: 2
---

Butterfly 提供多種儲存筆記的方式。您可以使用裝置儲存空間或雲端儲存空間（WebDAV）。

## 資料儲存目錄 {#data-directory}

資料目錄用來存放文件、範本和資源包。桌面版的資料目錄位於 `
/Documents/Linwood/Butterfly`。行動裝置上的位置是 `getExternalFilesDir(null)/Linwood/Butterfly`。也可以在[設定 → 資料](../settings/#data-and-connections)中變更。

這個目錄包含 `Documents`、`Templates` 和 `Packs` 三個資料夾。

變更**設定 → 資料 → 資料目錄**會將現有應用程式資料移至新目錄。若要保留此目錄並瀏覽其他資料夾，請新增本機連線。

## 本機連線 {#local}

在原生應用程式中，開啟**設定 → 連線 → 新增連線 → 本機**。選擇名稱和基底目錄，再選取**建立**。為每個要瀏覽的儲存位置新增一個連線。在檔案檢視畫面使用**來源**切換預設儲存位置和各個連線。也可以在設定中選取預設連線。

若連線的基底目錄為 `/mnt/data/notes`，預設會將筆記儲存至 `/mnt/data/notes/Documents`、範本儲存至 `/mnt/data/notes/Templates`、資源包儲存至 `/mnt/data/notes/Packs`。開啟**進階**可變更下列目錄：

| 文件目錄                                 | 筆記儲存位置                      |
| ------------------------------------ | --------------------------- |
| 空白                                   | 此連線已停用文件目錄                  |
| `Documents` (預設值) | `/mnt/data/notes/Documents` |
| `myfolder`                           | `/mnt/data/notes/myfolder`  |
| `.`                                  | 直接儲存在 `/mnt/data/notes` 中   |
| `/mnt/other/notes`（絕對路徑）             | `/mnt/other/notes`          |

範本和資源包的目錄欄位也適用相同規則。將欄位留空可為此連線停用該類目錄，不會建立替代資料夾。使用 `.` 可將檔案直接儲存至基底資料夾。若基底目錄留空，所有啟用的目錄都必須使用絕對路徑。選取目錄只會授予該資料夾的存取權，不會匯入或移動其中現有的檔案。現有連線會保留已設定的目錄結構。

**檔案檢視畫面中的路徑**是相對於所選來源的 Documents 目錄。例如，連線中的 `/myfolder/note.bfly` 在 Documents 目錄為 `/mnt/data/notes` 時，對應磁碟上的 `/mnt/data/notes/myfolder/note.bfly`。請勿在檔案檢視畫面或範本的筆記目錄中輸入完整的裝置路徑。請在連線的目錄設定中輸入裝置路徑。

### 開啟與移除連線

從連線開啟筆記時，路徑後方會顯示 `@connection_name` 以標明來源。從裝置檔案管理員開啟的 `.bfly` 或 `.tbfly` 筆記使用裝置上的路徑，儲存時會寫回原檔案。此時無須連線名稱。匯入其他格式後，儲存時會建立新的 Butterfly 筆記。

移除連線只會刪除 Butterfly 中的連線設定。已連線目錄中的筆記、範本和資源包不會被刪除或移動。重新新增連線即可瀏覽這些內容。若已開啟文件的連線被移除，就無法再透過該連線儲存文件。請重新連線，或將筆記匯出至其他資料夾。

## 網頁版 {#web}

應用程式資料會儲存在瀏覽器中。資料保存在本機儲存空間。開啟瀏覽器的開發人員工具即可查看資料。

## 原生平台

應用程式預設會將資料儲存至文件資料夾下的「Linwood/Butterfly」子資料夾。首次儲存資料時會建立此資料夾。您可以在設定中變更這個資料夾。

## 遠端儲存空間 {#remote}

:::note

網頁版不提供這項功能。

:::

應用程式資料也可以儲存在遠端伺服器上。若要與他人分享資料或在多台電腦上使用，這項功能很實用。目前僅支援 `WebDAV` 通訊協定。

若要新增遠端伺服器，請開啟[設定 → 連線](../settings/#data-and-connections)並新增連線。請輸入遠端伺服器的網址、使用者名稱和密碼。接著即可指定儲存資料的資料夾。

請參閱下列文件以取得 WebDAV 網址：

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html)（格式為 `https://nextcloud.example.com/remote.php/dav/files/username/`，請將 `username` 和 `nextcloud.example.com` 換成實際值）

### Nextcloud 使用說明

#### 如何取得網址

1. 開啟`檔案`
  ![](@assets/img/webDAV/URLstep1.png)
2. 按一下側邊欄底部的`檔案設定`
  ![](@assets/img/webDAV/URLstep2.png)
3. 向下捲動至 `WebDAV` 區段，複製其中顯示的完整網址
  ![](@assets/img/webDAV/URLstep3and4.png)
4. 切換到 Butterfly，將網址貼到網址輸入欄位
  ![](@assets/img/webDAV/URLstep5.png)

#### 如何取得密碼與使用者名稱

1. 按一下角落的大頭貼，開啟 Nextcloud 帳號資訊。
2. 接著按一下`設定`
  ![](@assets/img/webDAV/Name1.png)
3. 在「安全性」分頁中向下捲動至`裝置與工作階段`。
4. 在應用程式名稱欄位輸入任意名稱。
   - 例如，「Butterfly 連線」清楚又好辨認。
5. 按一下`建立新的應用程式密碼`按鈕
  ![](@assets/img/webDAV/Name2.png)
6. 驗證身分後，複製頁面顯示的應用程式密碼使用者名稱，貼到 Butterfly 的使用者名稱欄位
  ![](@assets/img/webDAV/Name3.png)
7. 最後，複製密碼並貼到 Butterfly 的密碼欄位
  ![](@assets/img/webDAV/Name4.png)

#### 完成連線設定

完成上述步驟後，按一下`連線`。

若設定正確，彈出視窗下方會出現新的輸入欄位。
![彈出視窗清單下方出現兩個新的輸入欄位](@assets/img/webDAV/Directory1.jpg)

在`名稱`欄位為這個連線指定任意名稱。

接著，在`目錄`欄位指定 Butterfly 在雲端儲存資料的位置。

例如，在`目錄`中輸入 `ButterflyDocs`，Butterfly 就會將所有檔案儲存至雲端的 `ButterflyDocs` 資料夾。

:::note

- 為求保險，請避免在資料夾名稱中使用特殊符號。
- 若資料夾不存在，Butterfly 會自動建立。
:::

最後，輸入用來儲存 Butterfly 筆記的資料夾名稱，按一下`建立`。

設定完成。現在應該可以正常同步至雲端了。 🎉

### 離線同步 {#offline}

這項功能可讓您離線編輯遠端伺服器上的檔案。開啟檔案或資料夾的快顯選單，按一下`同步`。檔案或資料夾會下載並儲存到本機。若要同步整個根目錄，請勾選建立對話方塊中的核取方塊，或在設定中選取遠端連線，再勾選管理區段中的核取方塊。

有以下幾項限制：

- 離線時無法刪除檔案或資料夾。
- 離線時無法新增、編輯或刪除範本。

## 其他儲存方式

使用原生應用程式時，也可以透過偏好的平台同步應用程式目錄。
Google 雲端硬碟提供 Windows [官方應用程式](https://www.google.com/drive/download/)，Play 商店也有非官方應用程式。在 Linux 上，也可使用系統內建的遠端儲存功能，將資料目錄改為該位置，或按一下「新增連線」加入外部儲存空間。

## 支援的檔案類型 {#supported-file-types}

Butterfly 支援匯入 SVG、Butterfly 筆記（.bfly）和 Butterfly 原始筆記（.tbfly）。

如需將檔案匯入文件或產生輸出檔案的步驟，請參閱[匯入](../importing/)和[匯出](../exporting/)。

### Butterfly 筆記 (.bfly)

建議使用此格式儲存筆記。

這是包含筆記資訊的 ZIP 壓縮檔，其中大部分資訊儲存在 JSON 檔案中。這些 JSON 檔案的原始格式未經排版，不方便直接閱讀。

### Butterfly 原始筆記 (.tbfly)

建議搭配 Git 等版本控制軟體使用此格式。

這是 _JSON_ 檔案，**並非** ZIP 壓縮檔。所有筆記資訊都儲存在同一個 JSON 檔案中，經過排版，方便閱讀。載入速度比一般 Butterfly 筆記慢。

### SVG

此檔案類型不會儲存筆記資訊！匯入時，Butterfly 會將此檔案視為一張圖片。

_僅在_不希望使用 Butterfly 修改筆記時使用此格式。
