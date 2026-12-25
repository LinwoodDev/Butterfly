---
title: 从 Microsoft OneNote 导入
---

:::note
此功能仅适用于 Butterfly 2.6.0-beta.1 及更高版本。
:::

Butterfly 可以将 Microsoft OneNote 分区和打包的笔记本转换为 Butterfly 文档。

## 支持的文件类型

Butterfly 支持以下 OneNote 格式：

- `.one` — 单个 OneNote 分区
- `.onepkg` — 打包的 OneNote 笔记本，包含多个分区和分区组

迁移整个笔记本时，使用 `.onepkg` 格式通常最方便。如果只想迁移一个分区，请使用 `.one`。

Butterfly 目前无法直接导入单独的 `.onetoc2` 文件或从 OneNote 网页版下载的 ZIP 文件。

:::note
在检查完导入的文档之前，请保留原始 OneNote 文件。导入时会转换格式，Butterfly 无法完全还原 OneNote 的部分功能。
:::

## 从 OneNote 桌面应用导出

以下说明适用于 Microsoft 365 和较新桌面版 Microsoft Office 中的 Windows 版 OneNote 桌面应用。

导出前，请等待 OneNote 完成笔记本同步。对于存储在 OneDrive 或 SharePoint 中的笔记本，这一步尤为重要。

### 导出整个笔记本

1. 在 OneNote 桌面应用中打开笔记本。
2. 选择左上角的**文件**。
3. 选择**导出**。
4. 在**导出当前内容**下，选择**笔记本**。
5. 在**选择格式**下，选择 **OneNote 包 (`*.onepkg`)**。
6. 选择**导出**。
7. 选择本地文件夹并输入导出文件的名称。
8. 选择**保存**。

现在可以将生成的 `.onepkg` 文件导入 Butterfly。

该文件包包含笔记本中的分区和分区组。 Butterfly 会按此结构为导入的页面命名并整理页面。

:::note
不同版本的 OneNote 提供的格式可能有所不同。如果没有 **OneNote 包 (`*.onepkg`)** 选项，请按以下说明将各个分区分别导出为 `.one` 文件。
:::

### 导出单个分区

1. 在 OneNote 桌面应用中打开笔记本。

2. 选择要导出的分区。

3. 选择**文件**。

4. 选择**导出**。

5. 在**导出当前内容**下，选择**分区**。

6. 在**选择格式**下，选择 **OneNote 分区 (`*.one`)**。

   在某些版本的 OneNote 中，此选项可能名为 **OneNote 2010–2016 分区 (`*.one`)**。

7. 选择**导出**。

8. 选择本地文件夹并输入分区名称。

9. 选择**保存**。

对要迁移到 Butterfly 的每个分区重复上述步骤。

分别导出各个分区时，无法在一个文件中保留笔记本的完整层次结构。每个 `.one` 文件都要单独导入。

### 要导入 OneNote 内容，请勿导出为 PDF

OneNote 的导出界面也提供 PDF、XPS 等格式。这些格式只保留页面呈现的效果，不保留原始 OneNote 结构。

如果想让 Butterfly 转换文本、手写笔迹、图片、表格和附件等可编辑内容，请选择 `.one` 或 `.onepkg`。

只有在仅需查看 OneNote 页面、无需编辑时，才建议使用 PDF 导入功能。

## 另一种方法：从 OneNote 网页版下载笔记本

Microsoft 也提供了通过 OneNote 网页版下载笔记本的功能。

此方法目前仅适用于存储在个人 OneDrive 帐户中的笔记本。存储在工作或学校 OneDrive 帐户或 SharePoint 中的笔记本不支持此方法。

1. 在浏览器中打开 OneNote 网页版。
2. 在笔记本列表中找到所需的笔记本。
3. 右键单击笔记本。
4. 选择**导出笔记本**。
5. 确认导出。
6. 等待笔记本下载完成。
7. 解压下载的 ZIP 压缩包。

解压后的笔记本通常包含各个分区的 `.one` 文件和一个 `.onetoc2` 目录文件。

Butterfly 目前无法直接导入下载的 ZIP 压缩包或 `.onetoc2` 文件。请逐个导入其中的 `.one` 分区文件。

如果想导入整个笔记本并尽可能保留其层次结构，建议优先使用 Windows 桌面应用中的 `.onepkg` 导出选项（如有）。

## 将文件导入 Butterfly

1. 打开 Butterfly。
2. 打开现有的 Butterfly 文档或新建文档。
3. 打开**添加**对话框。
4. 选择**OneNote**。
5. 选择导出的 `.one` 或 `.onepkg` 文件。
6. 等待 Butterfly 读取并转换文件。
7. 如果出现有关嵌入式 XPS 打印输出的对话框，请按提示完成操作。
8. 检查导入的页面。

一个 `.one` 文件可导入一个分区。一个 `.onepkg` 文件可以包含多个分区和分区组。

Butterfly 会为每个受支持的 OneNote 页面创建一个页面，并尝试保留支持的内容，包括：

- 文本和基本的富文本格式
- 手写内容和墨迹笔划
- 图片
- 表格
- 附件
- 可将 XPS 数据转换为 PDF 的文档打印页

导入到 Butterfly 的页面路径中会包含分区和分区组的名称。

## 导入限制

OneNote 和 Butterfly 使用不同的文档模型。因此，导入工具无法保证每个页面都能完全还原或所有内容都能编辑。

导入后，请特别检查以下内容：

- 文本位置和换行
- 当前设备上未安装的字体
- 复杂格式
- 表格和嵌套内容
- 公式和不常用的 OneNote 对象
- 嵌入的文件
- 页面背景
- 打印文档
- OneNote 页面之间的内部链接
- 受密码保护或已加密的分区

不支持或无法识别的 OneNote 对象可能会被忽略。解析时产生的警告也可能随导入的文档或页面一起保存。

导入大型笔记本可能需要一些时间。包含大量图片、附件或打印文档的笔记本还需要更多内存和磁盘空间。

## 打印文档和 XPS 文件

OneNote 可能会将插入的文件打印输出存储为 XPS 文件。 Butterfly 会以 PDF 元素的形式显示这些打印输出，因此必须先将 XPS 数据转换为 PDF。

### 自动转换

在桌面原生应用中，Butterfly 会先尝试运行以下命令：

```text
xpstopdf
```

只有已安装 `xpstopdf` 且可通过系统的 `PATH` 找到它时，才能自动转换。

如果找不到该命令或转换失败，Butterfly 会引导你手动转换。

Butterfly 网页版不支持自动转换 XPS。

### 手动转换

当 Butterfly 提示你手动转换 XPS 打印输出时：

1. 选择**手动转换**。
2. 选择**导出 XPS**。
3. 将导出的 `.xps` 文件保存在容易找到的位置。
4. 使用其他应用将 XPS 文件转换为 PDF。
5. 返回 Butterfly。
6. 点击**选择转换后的 PDF**。
7. 选择对应的 PDF 文件。

Butterfly 会先检查所选文件是否为有效的 PDF，然后再继续导入。

在文件选择器中取消选择只会返回转换对话框，不会取消整个 OneNote 导入过程。

也可以选择：

- **跳过此文件** — 仅跳过当前打印输出
- **跳过所有 XPS 文件** — 跳过剩余的所有 XPS 打印输出，继续导入笔记本中的其他内容
- **重新导出 XPS** — 另存一份当前 XPS 文件的副本

跳过 XPS 打印输出不会跳过所在的 OneNote 页面，也不会取消笔记本其余内容的导入。只会忽略受影响的打印文档。

:::caution[MuPDF 与 OneNote XPS 文件]
MuPDF 无法正确处理 OneNote 生成或嵌入的 XPS 文件。

请勿使用基于 MuPDF 的工具（包括 `mutool`）转换这些文件。请改用其他 XPS 转 PDF 工具。
:::

如果多个 OneNote 打印页引用同一份 XPS 文档，Butterfly 会重复使用已转换的 PDF，不会反复要求转换。

## 故障排除

### Butterfly 中找不到 OneNote 选项

请确认当前版本的 Butterfly 支持导入 OneNote 文件。导入工具支持扩展名为 `.one` 和 `.onepkg` 的文件。

### OneNote 没有提供 `.onepkg` 格式

可用的导出格式取决于 OneNote 版本和帐户配置。

请改为将每个分区分别导出为 `.one` 文件。如果笔记本存储在个人 OneDrive 中，也可以从 OneNote 网页版下载笔记本，解压后分别导入其中的 `.one` 文件。

### Butterfly 提示需要 `xpstopdf`

笔记本中有一份或多份打印文档以 XPS 格式存储。

请安装 `xpstopdf` 并确保系统能通过 `PATH` 找到它，也可以选择手动转换。

### 转换后的 PDF 未通过验证

请确认选中的是实际转换得到的 PDF，而非原始 XPS 文件或仅更改了名称的文件。

仅将文件扩展名从 `.xps` 改为 `.pdf` 无法转换文档。

### 导入后缺少打印输出

可能是 XPS 转换失败，也可能是跳过了该文件。请重新导入笔记本，并在 Butterfly 显示转换对话框时提供转换后的 PDF。

### 部分内容缺失或格式发生变化

OneNote 解析器或 Butterfly 的文档模型可能尚不支持该对象。请保留原始 OneNote 笔记本，以便与导入结果对比。

## 致谢

Butterfly 的 OneNote 导入功能使用基于 [onenote.rs](https://github.com/msiemens/onenote.rs) 的 Dart 和 Flutter 绑定。该项目是用 Rust 编写的开源 Microsoft OneNote 文件解析器。

特别感谢 Matthias Siemens 和 `onenote.rs` 的所有贡献者为研究和实现 OneNote 文件格式所做的工作。正是有了他们的项目，Butterfly 才能原生支持导入 OneNote 文件。

`onenote.rs` 是一个独立的开源项目，与 Microsoft 没有关联，也未获得 Microsoft 的认可。
