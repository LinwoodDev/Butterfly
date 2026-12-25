---
title: 저장소
sidebar_position: 2
---

Butterfly에서는 여러 방법으로 노트를 저장할 수 있습니다.
기기 저장소 또는 클라우드 저장소(WebDAV)를 사용합니다.

## 데이터 디렉터리 {#data-directory}

데이터 디렉터리는 문서, 템플릿, 팩이 저장되는 디렉터리입니다.
데스크톱에서는 `~/Documents/Linwood/Butterfly`에 있습니다.
모바일에서는 `getExternalFilesDir(null)/Linwood/Butterfly`에 있습니다.
[설정 → 데이터](../settings/#data-and-connections)에서도 변경할 수 있습니다.

이 디렉터리에는 `Documents`, `Templates`, `Packs` 폴더가 있습니다.

**설정 → 데이터 → 데이터 디렉터리**를 변경하면 기존 앱 데이터가
새 디렉터리로 이동합니다. 현재 디렉터리를 유지하면서 다른 폴더도 탐색하려면
로컬 연결을 추가하세요.

## 로컬 연결 {#local}

네이티브 앱에서는 **설정 → 연결 → 연결 추가 → 로컬**을 여세요.
이름과 기본 디렉터리를 지정한 다음 **만들기**를 선택하세요. 탐색하려는 저장 위치마다
연결을 추가하세요. 파일 보기의 **소스**에서
기본 저장소와 다른 연결 간에 전환할 수 있습니다. 설정에서
기본 연결을 선택할 수도 있습니다.

기본 디렉터리가 `/mnt/data/notes`인 연결은 기본적으로 노트를
`/mnt/data/notes/Documents`에, 템플릿을 `/mnt/data/notes/Templates`에, 팩을
`/mnt/data/notes/Packs`에 저장합니다. 디렉터리를 변경하려면 **고급**을 여세요.

| 문서 디렉터리                                      | 노트 저장 위치                    |
| -------------------------------------------- | --------------------------- |
| 비어 있음                                        | 이 연결에서는 문서가 비활성화됨           |
| `Documents` (기본값)         | `/mnt/data/notes/Documents` |
| `myfolder`                                   | `/mnt/data/notes/myfolder`  |
| `.`                                          | `/mnt/data/notes`에 직접 저장    |
| `/mnt/other/notes`(절대 경로) | `/mnt/other/notes`          |

템플릿 및 팩 디렉터리 입력란에도 같은 규칙이 적용됩니다. 입력란을 비워 두면
해당 연결에서 그 디렉터리 유형이 비활성화되며 대체 폴더는
만들어지지 않습니다. 기본 폴더에 직접 저장하려면 `.`을 사용하세요.
기본 디렉터리를 비워 두면 활성화된 모든 디렉터리에 절대 경로를 사용해야 합니다.
디렉터리를 선택하면 해당 폴더에 대한 접근 권한이 추가되며 기존 파일을
가져오거나 옮기지는 않습니다. 기존 연결의 디렉터리 구성은 유지됩니다.

**파일 보기 안의** 경로는 선택한 소스의 Documents
디렉터리를 기준으로 지정합니다. 예를 들어 연결 안의 경로가 `/myfolder/note.bfly`이고 Documents
디렉터리가 `/mnt/data/notes`이면 디스크상의 경로는 `/mnt/data/notes/myfolder/note.bfly`입니다.
파일 보기나 템플릿의 노트 디렉터리에는 기기의 전체 경로를 입력하지 마세요.
기기 경로는 연결의 디렉터리 설정에 입력하세요.

### 연결 열기 및 삭제

연결에서 연 노트는 출처를 구분할 수 있도록
경로 뒤에 `@connection_name`이 표시됩니다. 기기의 파일 관리자에서 연 `.bfly` 또는 `.tbfly` 노트는
기기 경로를 사용하며 원래 파일에 다시 저장됩니다. 이 경우에는
연결 이름이 필요하지 않습니다. 다른 형식을 가져온 후 저장하면 새 Butterfly 노트가 만들어집니다.

연결을 제거하면 Butterfly에서 해당 연결의 설정만 삭제됩니다. 연결된 디렉터리의 노트, 템플릿 또는 팩은
삭제되거나 이동하지 않습니다. 다시 탐색하려면
연결을 다시 추가하세요. 열려 있는 문서의 연결을 제거하면
그 연결에 저장할 수 없습니다. 다시 연결하거나 노트를 다른 폴더로 내보내세요.

## Web {#web}

애플리케이션 데이터는 브라우저에 저장됩니다. 브라우저의 로컬 저장소를 사용합니다.
브라우저에서 개발자 도구를 열면 데이터를 확인할 수 있습니다.

## 네이티브 플랫폼

기본적으로 앱은 문서 폴더의 ‘Linwood/Butterfly’ 하위 폴더에 데이터를 저장합니다. 이 폴더는 데이터를 처음 저장할 때 만들어집니다. 설정에서 이 폴더를 변경할 수 있습니다.

## 원격 저장소 {#remote}

:::note

웹에서는 이 기능을 사용할 수 없습니다.

:::

앱 데이터를 원격 서버에 저장할 수 있습니다. 다른 사람과 데이터를 공유하거나 여러 대의 컴퓨터를 사용할 때 유용합니다. 현재는 `WebDAV` 프로토콜만 지원합니다.

원격 서버를 추가하려면 [설정 → 연결](../settings/#data-and-connections)을 열고 연결을 추가하세요.
원격 서버 URL과 사용자 이름, 비밀번호를 입력하세요. 그런 다음 데이터를 저장할 폴더를 지정할 수 있습니다.

WebDAV URL을 확인하려면 다음 문서를 참고하세요.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (URL 형식은 `https://nextcloud.example.com/remote.php/dav/files/username/`입니다. `username`과 `nextcloud.example.com`을 실제 값으로 바꾸세요.)

### Nextcloud 사용 안내

#### URL 확인 방법

1. 파일(`Files`)로 이동하세요.
  ![](@assets/img/webDAV/URLstep1.png)
2. 사이드바 아래의 파일 설정(`Files settings`) 버튼을 누르세요.
  ![](@assets/img/webDAV/URLstep2.png)
3. `WebDAV` 섹션까지 아래로 스크롤한 다음 표시된 URL 전체를 복사하세요.
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Butterfly로 전환하여 URL 입력란에 주소를 붙여넣으세요.
  ![](@assets/img/webDAV/URLstep5.png)

#### 비밀번호와 사용자 이름 확인 방법

1. 화면 모서리의 프로필 사진을 눌러 Nextcloud 계정 정보로 이동하세요.
2. 그런 다음 설정(`Settings`)을 누르세요.
  ![](@assets/img/webDAV/Name1.png)
3. 보안 탭에서 기기 및 세션(`Devices & sessions`)까지 아래로 스크롤하세요.
4. 앱 이름 입력란에 원하는 이름을 입력하세요.
   - ‘Butterfly Connection’처럼 쉽게 구분할 수 있는 명확한 이름이 좋습니다.
5. 새 앱 비밀번호 만들기(`Create new app password`) 버튼을 누르세요.
  ![](@assets/img/webDAV/Name2.png)
6. 인증 후 페이지에 표시되는 앱 비밀번호용 사용자 이름을 복사하여 Butterfly의 사용자 이름 입력란에 붙여넣으세요.
  ![](@assets/img/webDAV/Name3.png)
7. 마지막으로 비밀번호를 복사하여 Butterfly의 비밀번호 입력란에 붙여넣으세요.
  ![](@assets/img/webDAV/Name4.png)

#### 연결 설정 마무리

위 단계를 완료한 다음 연결(`Connect`) 버튼을 누르세요.

모두 올바르게 입력했다면 팝업 아래쪽에 새 항목이 표시됩니다.
![팝업 목록 아래에 새 입력란 두 개가 표시된 모습](@assets/img/webDAV/Directory1.jpg)

이름(`Name`) 입력란에 이 연결의 이름을 입력하세요. 원하는 이름을 사용할 수 있습니다.

그런 다음 디렉터리(`Directory`) 입력란에 Butterfly가 이 클라우드 저장소에서 사용할 저장 위치를 입력하세요.

예를 들어
`ButterflyDocs`를 디렉터리(`Directory`)에 입력하면 Butterfly는 클라우드 저장소의 `ButterflyDocs` 폴더에 모든 파일을 저장합니다.

:::note

- 문제를 방지하려면 폴더 이름에 특수 문자를 사용하지 마세요.
- 폴더가 없으면 Butterfly가 새로 만듭니다.
:::

마지막으로 Butterfly 노트를 저장할 폴더 이름을 입력한 후 만들기(`Create`)를 누르세요.

설정이 끝났습니다. 이제 클라우드 동기화가 작동할 것입니다. 🎉

### 오프라인 동기화 {#offline}

이 기능으로 오프라인에서도 원격 서버의 파일을 편집할 수 있습니다.
파일이나 폴더의 팝업 메뉴를 열고 동기화(`Sync`)를 클릭하세요. 해당 파일이나 폴더를 다운로드하여 로컬에 저장합니다. 루트 디렉터리 전체를 동기화하려면 만들기 대화 상자에서 체크 표시를 클릭하거나 설정에서 원격 저장소를 클릭한 뒤 관리 섹션의 체크 표시를 클릭하세요.

다음과 같은 제한 사항이 있습니다.

- 오프라인에서는 파일이나 폴더를 삭제할 수 없습니다.
- 오프라인에서는 템플릿을 추가하거나 편집하거나 삭제할 수 없습니다.

## 다른 저장 방식

기기에 설치한 네이티브 앱에서는 즐겨 쓰는 플랫폼과 애플리케이션 디렉터리를 동기화할 수도 있습니다.
Google Drive는 Windows용 [공식 앱](https://www.google.com/drive/download/)을 제공하며 Play 스토어에는 비공식 앱도 있습니다.
Linux에서는 운영체제의 원격 저장소 기능을 사용하고 데이터 디렉터리를 해당 위치로 변경하거나 연결 추가 버튼을 클릭하여 새 외부 저장소를 추가할 수도 있습니다.

## 지원하는 파일 형식 {#supported-file-types}

Butterfly는 SVG, Butterfly 노트(.bfly), Butterfly 원시 노트(.tbfly)를 가져올 수 있습니다.

문서에 파일을 가져오거나 출력 파일을 만드는 방법은 [가져오기](../importing/)와 [내보내기](../exporting/)를 참고하세요.

### Butterfly 노트 (.bfly)

노트를 저장할 때 권장하는 파일 형식입니다.

노트 정보가 주로 JSON 파일에 담겨 있는 ZIP 압축 파일입니다.
이 안의 JSON 파일은 사람이 원본을 쉽게 읽을 수 있는 형식으로 작성되지 않았습니다.

### Butterfly 원본 노트 (.tbfly)

Git과 같은 버전 관리 소프트웨어를 사용할 때 권장하는 파일입니다.

이 파일은 ZIP 압축 파일이 **아니라** _JSON_ 파일입니다.
노트의 모든 정보가 읽기 좋게 서식을 갖춘 하나의 JSON 파일에 담겨 있습니다. 일반 Butterfly 노트보다 불러오는 데 시간이 더 걸립니다.

### SVG

이 파일 형식은 노트 정보를 저장하지 않습니다!
Butterfly에서 이 파일을 가져오면 이미지 하나로 처리됩니다.

Butterfly로 노트를 수정하지 _않을 때만_ 사용하세요.
