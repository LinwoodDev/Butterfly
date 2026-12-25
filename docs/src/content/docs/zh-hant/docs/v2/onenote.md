---
title: 從 Microsoft OneNote 匯入
---

:::note
此功能僅適用於 Butterfly 2.6.0-beta.1 及後續版本。
:::

Butterfly 可將 Microsoft OneNote 節和封裝的筆記本轉換為 Butterfly 文件。

## 支援的檔案類型

Butterfly 支援下列 OneNote 格式：

- `.one` — 單一 OneNote 節
- `.onepkg` — 封裝的 OneNote 筆記本，包含多個節和節群組

若要移轉整本筆記本，使用 `.onepkg` 格式通常最方便。若只想移轉一個節，請使用 `.one`。

Butterfly 目前無法直接匯入單獨的 `.onetoc2` 檔案或從 OneNote 網頁版下載的 ZIP 檔。

:::note
檢查完匯入的文件之前，請保留原始 OneNote 檔案。匯入時會轉換格式，因此 Butterfly 可能無法完整呈現 OneNote 的部分功能。
:::

## 從 OneNote 桌面應用程式匯出

以下說明適用於 Microsoft 365 和較新版 Microsoft Office 桌面版所包含的 Windows 版 OneNote 桌面應用程式。

匯出前，請等候 OneNote 完成筆記本同步。如果筆記本儲存在 OneDrive 或 SharePoint，這個步驟尤其重要。

### 匯出整本筆記本

1. 在 OneNote 桌面應用程式中開啟筆記本。
2. 選取左上角的**檔案**。
3. 選取**匯出**。
4. 在**匯出目前項目**下，選取**筆記本**。
5. 在**選取格式**下，選取 **OneNote 套件 (`*.onepkg`)**。
6. 選取**匯出**。
7. 選擇本機資料夾，然後輸入匯出檔案的名稱。
8. 選取**儲存**。

現在可以將產生的 `.onepkg` 檔案匯入 Butterfly。

此套件包含筆記本中的節和節群組。 Butterfly 會依照這個結構為匯入的頁面命名並整理頁面。

:::note
不同版本的 OneNote 提供的格式可能不同。如果沒有 **OneNote 套件 (`*.onepkg`)** 選項，請依照下列說明，將各節分別匯出為 `.one` 檔案。
:::

### 匯出單一節

1. 在 OneNote 桌面應用程式中開啟筆記本。

2. 選取要匯出的節。

3. 選取**檔案**。

4. 選取**匯出**。

5. 在**匯出目前項目**下，選取**節**。

6. 在**選取格式**下，選取 **OneNote 節 (`*.one`)**。

   在某些版本的 OneNote 中，這個選項可能稱為 **OneNote 2010–2016 節 (`*.one`)**。

7. 選取**匯出**。

8. 選擇本機資料夾，然後輸入節的名稱。

9. 選取**儲存**。

針對要移轉到 Butterfly 的每個節，重複上述步驟。

分別匯出各節時，無法在單一檔案中保留筆記本的完整階層結構。每個 `.one` 檔案都要分別匯入。

### 若要匯入 OneNote 內容，請勿匯出為 PDF

OneNote 的匯出畫面也提供 PDF、XPS 等格式。這些格式僅保留頁面的呈現結果，不會保留原始的 OneNote 結構。

如果希望 Butterfly 轉換文字、手寫筆跡、圖片、表格和附加檔案等可編輯內容，請選擇 `.one` 或 `.onepkg`。

只有在需要檢視 OneNote 頁面而無須編輯時，才建議使用 PDF 匯入功能。

## 另一種方式：從 OneNote 網頁版下載筆記本

Microsoft 也提供透過 OneNote 網頁版下載筆記本的功能。

這個方法目前僅適用於儲存在個人 OneDrive 帳戶中的筆記本。如果筆記本儲存在公司或學校的 OneDrive 帳戶或 SharePoint，就無法使用這個方法。

1. 在瀏覽器中開啟 OneNote 網頁版。
2. 在筆記本清單中找到所需的筆記本。
3. 在筆記本上按一下滑鼠右鍵。
4. 選取**匯出筆記本**。
5. 確認匯出。
6. 等候筆記本下載完成。
7. 解壓縮下載的 ZIP 檔。

解壓縮後的筆記本通常包含各節的 `.one` 檔案和一個 `.onetoc2` 目錄檔。

Butterfly 目前無法直接匯入下載的 ZIP 壓縮檔或 `.onetoc2` 檔案。請逐一匯入其中的 `.one` 節檔案。

若要匯入整本筆記本並盡可能保留其階層結構，建議優先使用 Windows 桌面應用程式中的 `.onepkg` 匯出選項（如有）。

## 將檔案匯入 Butterfly

1. 開啟 Butterfly。
2. 開啟現有的 Butterfly 文件或建立新文件。
3. 開啟**新增**對話方塊。
4. 選取**OneNote**。
5. 選取匯出的 `.one` 或 `.onepkg` 檔案。
6. 等候 Butterfly 讀取並轉換檔案。
7. 如果出現有關內嵌 XPS 列印成品的對話方塊，請依照提示完成操作。
8. 檢查匯入的頁面。

每個 `.one` 檔案可匯入一個節。一個 `.onepkg` 檔案可包含多個節和節群組。

Butterfly 會為每個支援的 OneNote 頁面建立一個頁面，並嘗試保留下列支援的內容：

- 文字和基本的文字格式
- 手寫內容和筆墨筆劃
- 圖片
- 表格
- 附加檔案
- XPS 資料可轉換為 PDF 的文件列印頁面

匯入 Butterfly 的頁面路徑會包含節和節群組的名稱。

## 匯入限制

OneNote 和 Butterfly 使用不同的文件模型。因此，匯入工具無法保證每個頁面的外觀都與原稿完全一致，或所有內容都可編輯。

匯入後，請特別檢查下列內容：

- 文字位置和換行
- 目前裝置上未安裝的字型
- 複雜的格式
- 表格和巢狀內容
- 方程式和較少見的 OneNote 物件
- 內嵌檔案
- 頁面背景
- 列印文件
- OneNote 頁面之間的內部連結
- 受密碼保護或已加密的節

不支援或無法辨識的 OneNote 物件可能會被略過。剖析時產生的警告也可能與匯入的文件或頁面一併儲存。

匯入大型筆記本可能需要一些時間。包含大量圖片、附加檔案或列印文件的筆記本也需要更多記憶體和磁碟空間。

## 列印文件與 XPS 檔案

OneNote 可能會將插入的檔案列印成品儲存為 XPS 檔案。 Butterfly 會以 PDF 元素的形式顯示這些列印成品，因此必須先將 XPS 資料轉換為 PDF。

### 自動轉換

在桌面版原生應用程式中，Butterfly 會先嘗試執行下列指令：

```text
xpstopdf
```

必須先安裝 `xpstopdf`，且系統能透過 `PATH` 找到此程式，才能自動轉換。

如果找不到指令或轉換失敗，Butterfly 會引導你手動轉換。

Butterfly 網頁版不支援自動轉換 XPS。

### 手動轉換

當 Butterfly 提示你手動轉換 XPS 列印成品時：

1. 選取**手動轉換**。
2. 選取**匯出 XPS**。
3. 將匯出的 `.xps` 檔案儲存在容易找到的位置。
4. 使用其他應用程式將 XPS 檔案轉換為 PDF。
5. 返回 Butterfly。
6. 按一下**選取轉換後的 PDF**。
7. 選取對應的 PDF 檔案。

Butterfly 會先檢查選取的檔案是否為有效的 PDF，再繼續匯入。

在檔案選擇器中取消選取只會返回轉換對話方塊，不會取消整個 OneNote 匯入作業。

也可以選取：

- **略過此檔案** — 僅略過目前的列印成品
- **略過所有 XPS 檔案** — 略過其餘的 XPS 列印成品，繼續匯入筆記本中的其他內容
- **再次匯出 XPS** — 另存一份目前 XPS 檔案的複本

略過 XPS 列印成品不會略過所在的 OneNote 頁面，也不會取消匯入筆記本的其餘內容。只會略過受影響的列印文件。

:::caution[MuPDF 與 OneNote XPS 檔案]
MuPDF 無法正確處理 OneNote 產生或內嵌的 XPS 檔案。

請勿使用以 MuPDF 為基礎的工具（包括 `mutool`）轉換這些檔案。請改用其他 XPS 轉 PDF 工具。
:::

如果多個 OneNote 列印頁面參照同一份 XPS 文件，Butterfly 會重複使用已轉換的 PDF，不會多次要求轉換。

## 疑難排解

### 在 Butterfly 中找不到 OneNote 選項

請確認目前版本的 Butterfly 支援匯入 OneNote 檔案。匯入工具支援副檔名為 `.one` 和 `.onepkg` 的檔案。

### OneNote 未提供 `.onepkg` 格式

可用的匯出格式取決於 OneNote 版本和帳戶設定。

請改為將各節分別匯出為 `.one` 檔案。若筆記本儲存在個人 OneDrive 中，也可以從 OneNote 網頁版下載筆記本，解壓縮後分別匯入其中的 `.one` 檔案。

### Butterfly 提示需要 `xpstopdf`

筆記本中有一份或多份列印文件以 XPS 格式儲存。

請安裝 `xpstopdf` 並確認系統可透過 `PATH` 找到它，或改用手動轉換。

### 轉換後的 PDF 未通過驗證

請確認選取的是實際轉換後的 PDF，而非原始 XPS 檔案或僅重新命名的檔案。

光是將副檔名從 `.xps` 改為 `.pdf` 並不會轉換文件。

### 匯入後缺少列印成品

可能是 XPS 轉換失敗，或是略過了該檔案。請重新匯入筆記本，並在 Butterfly 顯示轉換對話方塊時提供轉換後的 PDF。

### 部分內容遺失或格式不同

OneNote 剖析器或 Butterfly 的文件模型可能尚未支援該物件。請保留原始 OneNote 筆記本，以便與匯入結果比對。

## 致謝

Butterfly 的 OneNote 匯入功能使用以 [onenote.rs](https://github.com/msiemens/onenote.rs) 為基礎的 Dart 和 Flutter 繫結。此專案是以 Rust 撰寫的開放原始碼 Microsoft OneNote 檔案剖析器。

特別感謝 Matthias Siemens 和 `onenote.rs` 的所有貢獻者為研究與實作 OneNote 檔案格式所付出的心力。有了他們的專案，Butterfly 才能原生支援匯入 OneNote 檔案。

`onenote.rs` 是獨立的開放原始碼專案，與 Microsoft 無關，也未獲得 Microsoft 的背書。
