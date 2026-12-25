---
title: 存储
sidebar_position: 2
---

Butterfly 提供多种保存笔记的方式。您可以使用设备存储空间或云存储（WebDAV）。

## 数据目录 {#data-directory}

数据目录用于存放文档、模板和资源包。桌面版的数据目录位于 `
/Documents/Linwood/Butterfly`。移动时，它在 `getExternalFilesDir(null)/Linwood/Butterfly` 中。也可以在[设置 → 数据](../settings/#data-and-connections)中更改。

在这个目录中，你会找到一个文件夹 `Documents`, `Templates` 和 `Packs` 。

更改**设置 → 数据 → 数据目录**会将现有应用数据移至新目录。如需保留此目录并浏览其他文件夹，请添加本地连接。

## 本地连接 {#local}

在原生应用中，打开**设置 → 连接 → 添加连接 → 本地**。选择名称和基础目录，然后选择**创建**。为每个需要浏览的存储位置添加一个连接。在文件视图中使用**来源**切换默认存储位置和各个连接。也可以在设置中选择默认连接。

对于基础目录为 `/mnt/data/notes` 的连接，默认将笔记保存到 `/mnt/data/notes/Documents`、模板保存到 `/mnt/data/notes/Templates`、资源包保存到 `/mnt/data/notes/Packs`。打开**高级**可更改以下目录：

| 文档目录                                 | 笔记存储位置                      |
| ------------------------------------ | --------------------------- |
| 空                                    | 此连接已禁用文档目录                  |
| `Documents` (默认值) | `/mnt/data/notes/Documents` |
| `myfolder`                           | `/mnt/data/notes/myfolder`  |
| `.`                                  | 直接保存在 `/mnt/data/notes` 中   |
| `/mnt/other/notes`（绝对路径）             | `/mnt/other/notes`          |

模板和资源包的目录字段也遵循相同规则。将字段留空可为此连接禁用该类目录，不会创建替代文件夹。使用 `.` 可将文件直接保存到基础文件夹。如果基础目录留空，所有启用的目录都必须使用绝对路径。选择目录只会授予该文件夹的访问权限，不会导入或移动其中已有的文件。现有连接会保留已配置的目录结构。

**文件视图中的路径**相对于所选来源的 Documents 目录。例如，连接中的 `/myfolder/note.bfly` 在 Documents 目录为 `/mnt/data/notes` 时，对应磁盘上的 `/mnt/data/notes/myfolder/note.bfly`。请勿在文件视图或模板的笔记目录中输入完整的设备路径。请在连接的目录设置中输入设备路径。

### 打开和移除连接

从连接打开笔记时，路径后会显示 `@connection_name` 以标明来源。从设备文件管理器打开的 `.bfly` 或 `.tbfly` 笔记使用设备上的路径，保存时会写回原文件。此时无需连接名称。导入其他格式后，保存时会创建新的 Butterfly 笔记。

移除连接只会删除 Butterfly 中的连接配置。已连接目录中的笔记、模板和资源包不会被删除或移动。重新添加连接即可浏览这些内容。如果已打开文档的连接被移除，就无法再通过该连接保存文档。请重新连接，或将笔记导出到其他文件夹。

## 网页版 {#web}

应用程序数据存储在您的浏览器。它存储在本地存储中。在您的浏览器中打开开发者工具，您将看到数据。

## 原生平台

应用默认将数据保存到文档文件夹下的“Linwood/Butterfly”子文件夹。首次保存数据时会创建此文件夹。此文件夹可以在设置中更改。

## 远程存储 {#remote}

:::note

此功能在网络上不可用。

:::

应用数据也可以存储在远程服务器上。如果您想要与其他人分享数据，或者如果您有多台计算机，这是有用的。目前只支持 `WebDAV` 协议。

要添加远程服务器，请打开[设置 → 连接](../settings/#data-and-connections)并添加连接。添加远程服务器的 URL 以及用户名和密码。之后您可以指定存储数据的文件夹。

请查阅以下文档以获取 WebDAV 网址：

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html)（格式为 `https://nextcloud.example.com/remote.php/dav/files/username/`，请将 `username` 和 `nextcloud.example.com` 替换为实际值）

### Nextcloud 使用说明

#### 如何获取 URL

1. 打开`文件`
  ![](@assets/img/webDAV/URLstep1.png)
2. 点击侧边栏底部的`文件设置`
  ![](@assets/img/webDAV/URLstep2.png)
3. 向下滚动到 `WebDAV` 部分，复制其中显示的完整网址
  ![](@assets/img/webDAV/URLstep3and4.png)
4. 切换到 Butterfly，将网址粘贴到网址输入框
  ![](@assets/img/webDAV/URLstep5.png)

#### 如何获取密码和用户名

1. 点击角落的头像，打开 Nextcloud 账户信息。
2. 然后点击`设置`
  ![](@assets/img/webDAV/Name1.png)
3. 在“安全”选项卡中向下滚动到`设备与会话`。
4. 在应用名称输入框中填写任意名称。
   - 例如，“Butterfly 连接”清晰又好辨认。
5. 点击`创建新的应用密码`按钮
  ![](@assets/img/webDAV/Name2.png)
6. 验证身份后，复制页面显示的应用密码用户名，粘贴到 Butterfly 的用户名输入框
  ![](@assets/img/webDAV/Name3.png)
7. 最后，复制密码并粘贴到 Butterfly 的密码输入框
  ![](@assets/img/webDAV/Name4.png)

#### 完成连接设置

完成上述步骤后，点击`连接`。

如果设置正确，弹窗下方会出现新的输入框。
![弹窗列表下方出现两个新输入框](@assets/img/webDAV/Directory1.jpg)

在`名称`输入框中为此连接指定任意名称。

然后，在`目录`输入框中指定 Butterfly 在云端存放数据的位置。

例如，在`目录`中输入 `ButterflyDocs`，Butterfly 就会把所有文件保存到云端的 `ButterflyDocs` 文件夹中。

:::note

- 为稳妥起见，请避免在文件夹名称中使用特殊符号。
- 如果文件夹不存在，Butterfly 会自动创建。
:::

最后，输入用于存放 Butterfly 笔记的文件夹名称，点击`创建`。

设置完成。现在应该可以正常同步到云端了。 🎉

### 离线同步 {#offline}

此功能允许您在离线时在远程服务器上编辑文件。在文件或文件夹中打开弹出菜单，然后点击“同步”。这将下载文件或文件夹并在本地保存。同步整个根目录， 点击创建对话框中的复选标记或点击设置中的远程，然后点击管理部分中的复选标记。

有一些限制：

- 您不能在离线时删除文件或文件夹。
- 您不能在离线时添加、编辑或删除模板。

## 其他存储方法

如果您在本地设备上，您也可以将应用程序目录与您最喜欢的平台同步。
Google 云端硬盘提供 Windows [官方应用](https://www.google.com/drive/download/)，Play 商店中也有非官方应用。在 Linux 上，也可使用系统自带的远程存储功能，将数据目录改为该位置，或点击“添加连接”添加外部存储。

## 支持的文件类型 {#supported-file-types}

Butterfly 支持导入 SVG、Butterfly 笔记（.bfly）和 Butterfly 原始笔记（.tbfly）。

有关将文件导入文档或生成输出文件的步骤，请参阅[导入](../importing/)和[导出](../exporting/)。

### Butterfly 笔记 (.bfly)

推荐使用此格式保存笔记。

这是一个包含笔记信息的 ZIP 压缩包，其中大部分信息保存在 JSON 文件中。这些 JSON 文件的原始格式未经排版，不便于直接阅读。

### Butterfly 原始笔记 (.tbfly)

建议搭配 Git 等版本控制软件使用此格式。

此文件是 _JSON_ 文件，**不是** ZIP 压缩包。所有笔记信息都保存在同一个 JSON 文件中，经过排版，便于阅读。加载速度比普通 Butterfly 笔记慢。

### SVG

此文件类型不会保存笔记信息！导入时，Butterfly 会将此文件视为一张图片。

_仅在_不希望使用 Butterfly 修改笔记时使用此格式。
