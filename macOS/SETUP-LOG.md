# 맥북 셋업 기록

새 MacBook을 바닥부터 설정하는 과정 기록. Claude Code와 함께 진행.

## 다음 맥에서는 이렇게

```bash
./setup.sh --check   # 현재 상태 점검
./setup.sh           # 전체 실행
```

```
mac-setup/
├── setup.sh          오케스트레이터 (사람 개입을 앞뒤로 몰아넣음)
├── Brewfile          설치할 패키지 선언
├── SETUP-LOG.md      이 문서 — 왜 그렇게 했는지, 어디서 막혔는지
└── scripts/
    ├── git-identity.sh
    ├── ssh-config.sh
    ├── display-more-space.sh
    └── rectangle.sh
```

**설계 원칙: 사람 개입을 앞뒤로 몰아넣고 가운데를 통으로 자동화한다.**

| 순서 | 누가 | 내용 |
|---|---|---|
| ① 앞 | 사람 | TCC 권한 2개 (0번 항목) — 보안 결정이라 위임 불가 |
| ② 앞 | 사람 | `sudo -v` 비밀번호 **1회** — 이후 keepalive로 유지 |
| ③ 중간 | 자동 | CLT · Homebrew · Brewfile · 각종 설정 주입 |
| ④ 뒤 | 사람 | `gh auth login`, SSH passphrase — 자격증명이라 위임 불가 |

중간에 튀어나오는 GUI 창(앱 첫 실행 안내 등)은 Claude가 화면을 캡처해 좌표로 클릭한다.
0번 항목의 권한이 그걸 가능하게 한다.

Claude가 **하지 않는 것**: 비밀번호·passphrase 입력, TCC 권한 토글 클릭.
단, **NoUnique-KeyMap, Ghostty, Rectangle, Tailscale은 예외**다. Claude가 [`grant-permissions.sh`](grant-permissions.sh)로 스위치를 켠다(2026-12-29 사용자 결정. Tailscale은 VPN 구성 허용과 네트워크 확장 스위치).
사람은 확인 창에 Touch ID/암호만 넣는다. 다른 앱에는 이 예외를 적용하지 않는다.
전자는 자격증명이고 후자는 "Claude에게 권한을 줄지"를 결정하는 스위치라, 사람 몫이다.

### 사람 개입 체크리스트 — 시작 전에 전부 알려주고, 필요한 순간에 바로 말할 것

두 번째 맥(2026-11-17)에서 이 목록을 미리 공유하지 않아 사람이 사후에 하나씩 발견했다.
**Claude는 셋업을 시작하기 전에 아래 표를 사용자에게 먼저 보여주고, 각 항목이 필요해지는
순간 즉시 알린다.** 화면에 권한/확인 창이 뜨면 기다리지 말고 바로 캡처해서 보고한다.

| 시점 | 무엇 | 왜 사람이 |
|---|---|---|
| 시작 전 | 손쉬운 사용: 소문자 `claude` 켜기 | TCC |
| 시작 전 | **선택은 전부 setup.sh 맨 처음에 받는다**: 선택 앱(Brewfile.optional) 하나씩 y/N, SSH 키 출처(NAS 복원/gh 새로 생성/나중에) → 요약 확인 후 진행 | 기계마다 다름 |
| 시작 전 | 화면 기록: `+`로 `~/Library/Application Support/Claude/claude-code/<버전>/<해시>/claude.app` 추가 → **Claude 앱 재시작** | TCC. 목록에 자동으로 안 뜬다 |
| setup.sh 앞 | `sudo -v` 비밀번호 (한/영 확인) | 자격증명 |
| 시작 전 | Dock 옵션: 업무용 PC 자리 / Apple TV·음악 빼기 (setup.sh가 묻는다, 17번) | 기계마다 다름 |
| setup.sh 뒤 | NoUnique-KeyMap·Ghostty·Rectangle 권한 확인 창에 **Touch ID/암호** (스위치는 `grant-permissions.sh`가 켠다, 9번·12번·15번) | 자격증명 |
| setup.sh 앞 | `sysadminctl -screenLock 3600 -password -` (sudo 바로 다음으로 옮김) | 관리자 비밀번호 |
| setup.sh 뒤 | `gh auth login` (SSH, 기존 키 업로드 또는 생성) | 자격증명 |
| setup.sh 뒤 | Slack 로그인 → 모양에서 색상 모드 **시스템** (30번) | 계정 자격증명, 앱 안 설정 |
| setup.sh 뒤 | `claude`, `codex` 첫 실행 로그인 (31번) | 계정 자격증명 |
| setup.sh 뒤 | Tailscale: 네트워크 확장 확인 창에 **Touch ID/암호**, 그다음 메뉴 막대에서 로그인 (32번) | 자격증명 |
| setup.sh 뒤 | 기본 브라우저 Chrome 지정 | 시스템 확인 창 |
| 수시 | "로컬 네트워크 기기 찾기" 허용 창 → **기본은 허용 안 함**, 꼭 필요한 것만 허용 (허용: Bambu Studio — LAN 프린터 / 거부: Stats 등) | 사용자 방침 |
| 수시 | "claude가 ○○을 제어하려 함"(자동화) 창 | TCC. 가능하면 이런 창이 안 뜨는 방법을 쓴다 |
| 복원 시 | NAS SMB 로그인 | 자격증명 |
| 선택: Fusion (설치 전) | 개인정보 보호 및 보안 > **앱 관리**에서 `Install Autodesk Fusion` 켜기 (목록에 없으면 설치 프로그램을 한 번 실행해 막히게 한 뒤 나타남) | TCC. 안 켜면 설치가 조용히 깨진다 |
| 선택: Fusion | 첫 실행 Autodesk 로그인 → "개인용(비상업적)" 라이선스 선택 | 계정 자격증명 |
| 선택: Bambu Studio | 첫 실행 마법사(지역 아시아 태평양·프린터 **P2S**) → 계정 **가입**(생년월일·이메일·인증 코드·비밀번호) 또는 로그인 | 계정 자격증명 |

### 경고창 처리 규칙 — 앱을 실행하거나 설치한 직후엔 반드시 화면을 확인한다

두 번째 맥에서 경고창이 떠 있는데 Claude가 모르고 다음 작업으로 넘어가 사람이 매번 지적해야 했다.

- **앱을 실행(`open -a`)·설치·재시작한 직후, GUI를 건드리는 스크립트를 돌린 직후에는
  `screencapture`로 화면을 확인한다.** 창이 떠 있으면 다음 작업으로 넘어가지 않는다.
- Claude가 바로 처리하는 창: 출처가 확인된 앱의 첫 실행 확인("인터넷에서 다운로드된 앱"),
  로컬 네트워크 요청 거부, 앱 자체 안내 창(이 문서에 결정이 기록된 것).
- NoUnique-KeyMap의 "키스트로크를 받으려고 합니다" 창, Ghostty·Rectangle의 손쉬운 사용 요청 창, Tailscale의 VPN 구성·네트워크 확장 창: 묻지 말고
  `bash grant-permissions.sh`로 처리한다. Touch ID/암호 창이 뜨면 그것만 사람에게 알린다.
- 사람에게 즉시 알리는 창: 그 밖의 TCC 권한 부여(손쉬운 사용·화면 기록·자동화·앱 관리), 비밀번호,
  이 문서에 결정이 없는 선택지. **알릴 때는 무슨 창인지, 왜 떴는지, 권장 선택을 같이 말한다.**
- 처리한 창은 이 문서에 기록한다. 다음 맥에서는 결정이 이미 있으므로 묻지 않고 처리한다.

## 머신 정보

| 항목 | 값 |
|---|---|
| 시작일 | 2026-08-15 |
| 아키텍처 | arm64 (Apple Silicon) |
| macOS | 26.6.1 (25G76) |
| 사용자 | nounique (admin 그룹) |
| 기본 셸 | /bin/zsh |

---

## 0. Claude에게 컴퓨터 제어 권한 주기 ⭐

**이 항목을 가장 먼저 해야 한다.** 이게 없으면 GUI 창이 뜰 때마다 사람이 클릭해야 하고,
"명령 한 줄로 맥 전체 세팅"이 성립하지 않는다.

시스템 설정 > 개인정보 보호 및 보안 에서 **두 항목** 모두 켠다:

| 항목 | 켜면 가능해지는 것 |
|---|---|
| **손쉬운 사용** | 창·버튼 읽기, 메뉴 조작, 키 입력 (`osascript` / System Events) |
| **화면 기록** | 화면 캡처 (`screencapture` → Claude가 이미지로 직접 확인) |

둘 다 있으면 **화면을 보고 좌표를 계산해 클릭**할 수 있다 (`brew install cliclick`).

### 함정: 목록에 `Claude`가 두 개 나온다

```
claude   ← 소문자, 일반 아이콘   ★ 이걸 켜야 한다
Claude   ← 대문자, Anthropic 아이콘
```

macOS의 권한(TCC)은 앱이 아니라 **코드 서명된 바이너리 단위**로 부여된다. Claude 데스크탑
앱은 실제 작업을 별도 서명된 하위 번들에 위임하므로 둘이 각각 등록된다:

```
/Applications/Claude.app                                  ← 대문자 Claude (UI 본체)
  └ Contents/Helpers/disclaimer
      └ ~/Library/Application Support/Claude/
            claude-code/<버전>/claude.app/.../claude       ← 소문자 claude ★ 명령이 실제로 도는 곳
          └ /bin/zsh
```

대문자만 켜면 계속 `-1728` / `-25211` 에러가 난다.

경로에 버전 번호가 박혀 있지만 TCC는 경로가 아니라 서명으로 식별하므로 업데이트돼도
권한은 유지된다. 업데이트 후 막히면 목록에서 다시 켜면 된다.

### 설정 창 바로 열기

```bash
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
```

### 동작 확인

```bash
osascript -e 'tell application "System Events" to get UI elements enabled'   # → true
osascript -e 'tell application "System Events" to tell process "Finder" to get name of front window'
screencapture -x /tmp/t.png && echo ok
```

### 한계: 접근성 API를 안 열어주는 앱이 있다

Rectangle이 그렇다. 프로세스는 보이는데 창 조회가 `-25211`로 막힌다.
이런 앱은 **좌표 클릭**으로 처리한다 — 앱의 협조가 필요 없다.

```bash
screencapture -x /tmp/s.png     # 화면을 캡처해서 Claude가 눈으로 확인
cliclick c:1342,535             # 논리 좌표로 클릭
```

**좌표 계산 주의**: 레티나 캡처는 논리 해상도의 2배다. 이 맥은 논리 1680x1050 →
캡처 3360x2100. `cliclick`은 **논리 좌표**를 쓰므로 캡처 이미지 좌표를 2로 나눠야 한다.

---

## 1. Xcode Command Line Tools ✅

```bash
xcode-select --install
```

**결과**

- 설치 경로: `/Library/Developer/CommandLineTools`
- 기본 git: `/usr/bin/git` → git 2.50.1 (Apple Git-155)

**메모**
Apple이 제공하는 git은 macOS 업데이트에 묶여 있어 버전이 뒤처진다. 그래서 2단계에서
Homebrew로 최신 git을 따로 설치하고 PATH 우선순위로 그쪽을 쓰게 만든다.

---

## 2. Homebrew 설치 ✅

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

**결과**

- Homebrew 6.0.17, 설치 경로 `/opt/homebrew` (Apple Silicon 표준 경로)

### 함정: sudo 비밀번호가 계속 틀렸다

설치 도중 `sudo: 3 incorrect password attempts` →
`Need sudo access on macOS (e.g. the user nounique needs to be an Administrator)!`

**원인은 한글 입력기.** 터미널 비밀번호 프롬프트에서 입력 소스가 한글이면 알파벳이
제대로 입력되지 않는다. 비밀번호는 화면에 표시되지 않으니 알아채기도 어렵다.
Homebrew의 에러 메시지는 "관리자가 아닌 것 같다"고 잘못 안내하는데, 실제로는
`id -Gn`으로 admin 그룹 소속이 이미 확인된 상태였다.

**해결**: `Caps Lock`(또는 `Ctrl+Space`)으로 영문 전환 후 재입력.

**다음 맥에서 쓸 순서** — 설치 스크립트를 통째로 다시 돌리기 전에 비밀번호부터 검증:

```bash
sudo -v
```

성공하면 인증이 5분간 캐시되므로, 이어서 설치 스크립트를 돌리면 비밀번호를 다시 묻지 않는다.

### PATH 설정

설치 후 `brew` 명령을 찾게 하려면 셸 설정이 필요하다. 로그인 셸에서 한 번만 평가되면
되므로 `~/.zshrc`가 아니라 `~/.zprofile`에 넣는다.

`~/.zprofile` (새로 생성):

```sh
# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"
```

`brew shellenv`는 `PATH`, `MANPATH`, `INFOPATH`를 한꺼번에 잡아준다. PATH를 직접
문자열로 박아 넣는 것보다 이 방식이 낫다.

---

## 3. Homebrew로 git 설치 ✅

```bash
brew install git
```

**결과**

- git 2.55.0 (의존성으로 `gettext`, `libunistring`, `pcre2` 함께 설치)
- Apple git 2.50.1 → Homebrew git 2.55.0

**검증** (`zsh -lc`로 새 로그인 셸에서 확인)

```
which git : /opt/homebrew/bin/git
version   : git version 2.55.0
```

PATH 앞부분:

```
/opt/homebrew/bin
/opt/homebrew/sbin
/usr/local/bin
/System/Cryptexes/App/usr/bin
/usr/bin      ← Apple git은 여기. 뒤에 있으므로 가려진다
```

`/opt/homebrew/bin`이 `/usr/bin`보다 앞에 오기 때문에 Homebrew git이 우선한다.
Apple git이 사라진 게 아니라 가려진 것이고, 필요하면 `/usr/bin/git`으로 직접 호출 가능.

**메모**
- `gitk`, `git-gui`는 별도 formula (`brew install git-gui`)
- `git-svn`도 별도 formula
- zsh 자동완성이 `/opt/homebrew/share/zsh/site-functions`에 설치됨. 아직 `~/.zshrc`가
  없어서 `compinit`이 안 돌아가므로 자동완성은 미작동 상태 — zsh 설정 단계에서 처리.

---

## 4. git 전역 신원 설정 ✅

```bash
git config --global user.name "NoUnique"
git config --global user.email "kofmap@gmail.com"
```

`~/.gitconfig` 생성됨:

```ini
[user]
	name = NoUnique
	email = kofmap@gmail.com
```

### 값을 추측하지 말고 GitHub에서 확인한 방법

`user.name`은 GitHub 로그인과 다를 수 있고, 대소문자 표기(`nounique` vs `NoUnique`)도
헷갈리기 쉽다. 기존 커밋과 신원이 어긋나면 GitHub 기여 그래프가 끊기므로 실제 값을 확인했다.

**1) 로그인의 정확한 대소문자** — GitHub API는 canonical 표기를 돌려준다
(URL은 대소문자를 구분하지 않으므로 아무렇게나 조회해도 된다):

```bash
curl -sS https://api.github.com/users/nounique | grep '"login"'
# → "login": "NoUnique"
```

프로필의 `name`과 `email` 필드는 둘 다 비공개(null)라서 여기서는 답이 안 나왔다.

**2) 실제 커밋 author** — 이게 진짜 근거다. 공개 저장소 커밋에는 author의 name/email이
그대로 들어 있다:

```bash
curl -sS "https://api.github.com/repos/NoUnique/<repo>/commits?author=NoUnique&per_page=30"
```

응답의 `commit.author.{name,email}`을 집계한 결과, 4개 저장소 74개 커밋이 전부
`NoUnique <kofmap@gmail.com>`으로 일치 → 이 값을 그대로 설정.

**메모**
- 커밋 이메일을 공개하고 싶지 않다면 GitHub의 `<id>+<login>@users.noreply.github.com`을
  쓰는 방법도 있다. 단, 이 계정은 이미 공개 커밋에 `kofmap@gmail.com`이 남아 있어
  지금 와서 바꿔도 실익이 없어 기존 값을 유지했다.
- zsh 주의: `for r in $repo` 처럼 따옴표 없는 변수 확장이 zsh에서는 단어 분리를
  하지 않는다(bash와 다름). 스크립트를 옮겨 쓸 때 걸린다.

---

## 5. GitHub CLI(gh) 설치 + 인증 ✅

```bash
brew install gh
gh auth login
```

gh 2.97.0 설치. `gh auth login`은 대화형이라 직접 실행해야 한다.

| 프롬프트 | 선택 |
|---|---|
| Where do you use GitHub? | GitHub.com |
| Preferred protocol for Git operations | **SSH** |
| Generate a new SSH key...? | Yes |
| Enter a passphrase | 설정함 |
| Title for your SSH key | (기본값 `GitHub CLI` → 나중에 변경, 6번 참고) |
| How would you like to authenticate? | Login with a web browser |

**결과** (`gh auth status`)

```
✓ Logged in to github.com account NoUnique (keyring)
  Git operations protocol: ssh
  Token scopes: 'admin:public_key', 'gist', 'read:org', 'repo'
```

### SSH 대신 HTTPS를 고를 뻔한 지점

"push할 때마다 아이디·비번을 입력해서 한 번 더 생각할 기회를 갖고 싶다"는 이유로 HTTPS를
고민했는데, 그건 성립하지 않는다:

- GitHub은 2021년 8월부터 git 작업에 **계정 비밀번호를 받지 않는다.** HTTPS는 비밀번호
  자리에 Personal Access Token을 넣어야 하는데, 손으로 칠 만한 문자열이 아니다.
- `gh auth login`에서 HTTPS를 고르면 gh가 credential helper로 등록돼 **아무것도 묻지 않게**
  된다. 프롬프트를 원하는 목적과 정반대다.

"매번 확인받고 싶다"를 실제로 구현하려면 SSH 키에 passphrase를 걸고 키체인에 **등록하지
않는** 쪽이다(매 접속마다 물어봄). 단 이건 push뿐 아니라 fetch/pull/clone 전부에 걸린다.
push에만 걸고 싶으면 키는 키체인에 넣고 pre-push 훅으로 확인 단계를 만드는 쪽이 정확하다.

→ 이번엔 **키체인 등록(편의) 쪽으로 결정.**

**메모**: `gh`의 인증 토큰과 SSH 키 passphrase는 서로 다른 것이다. 토큰은 gh가 알아서
macOS 키체인(keyring)에 넣지만, **SSH passphrase 키체인 연동은 gh가 해주지 않는다.**
6번에서 직접 설정.

---

## 6. SSH 키 + 키체인 연동 ✅

`gh auth login`이 `~/.ssh/id_ed25519`(ed25519, passphrase 있음)를 생성하고 GitHub에
자동 등록했다. 브라우저에서 공개키를 복붙하는 과정이 없어지는 게 gh를 먼저 설치한 이득.

### ~/.ssh/config (직접 작성)

```sshconfig
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519
  AddKeysToAgent yes
  UseKeychain yes
```

```bash
chmod 600 ~/.ssh/config
```

- `UseKeychain yes` — passphrase를 macOS 키체인에 저장. **재부팅 후에도 다시 묻지 않는다.**
- `AddKeysToAgent yes` — 키를 ssh-agent에 자동 등록. 별도 `ssh-add` 불필요.
- 두 옵션 덕분에 **최초 1회 접속 시 입력한 passphrase가 그대로 키체인에 들어간다.**

### 키 정리 — 제목 변경은 삭제 후 재등록

GitHub에 이전 키(`NoUnique-MacBookProM1`, ssh-rsa, 2025-07-30)가 남아 있었다. 확인 결과
**이 맥을 밀기 전의 키**였다:

```
Model Identifier : MacBookPro17,1
Chip             : Apple M1
ComputerName     : NoUnique-MacBookProM1
```

`~/.ssh`에 `id_rsa`가 없으므로 개인키는 이미 소실 → 아무도 못 쓰는 죽은 키. 삭제 안전.

**GitHub API에는 SSH 키 제목을 수정하는 엔드포인트가 없다.** 등록/삭제만 가능하므로
"이름 변경"은 삭제 후 같은 공개키를 새 제목으로 재등록하는 방식이다. 개인키는 그대로라
로컬 설정은 건드릴 필요 없다.

```bash
gh ssh-key delete <이전_RSA_키_ID> --yes
gh ssh-key delete <방금_등록된_키_ID> --yes
gh ssh-key add ~/.ssh/id_ed25519.pub --title "NoUnique-MacBookProM1"
gh ssh-key list   # 키 하나만 남았는지 확인
```

### 연결 검증

```bash
ssh -T git@github.com
```

- 최초 접속이므로 host 신뢰 확인 → `yes`
- passphrase 입력 → **이 시점에 키체인에 저장됨**
- `Hi NoUnique! You've successfully authenticated...` 출력되면 성공

**메모**: passphrase 입력도 화면에 표시되지 않는다. 2번의 한글 입력기 함정이 여기서도 동일.

**검증 결과** — 지문이 세 곳에서 모두 일치:

```bash
ssh-keygen -lf ~/.ssh/id_ed25519.pub   # 256 SHA256:LTPb2KEzmV0SA0pl8h/NpGV3Be/E0NfOhh+ow7g7iTc
ssh-add -l                             # 동일 지문 → 키체인 저장 + agent 등록 성공
gh ssh-key list                        # NoUnique-MacBookProM1 하나만 등록됨
```

`ssh-add -l`에 키가 보이면 키체인 연동이 된 것이다. 안 보이면 `~/.ssh/config`의
`UseKeychain`/`AddKeysToAgent`가 적용되지 않은 것이니 config 위치와 권한(600)을 확인.

### 정리: "이름 변경"이 실제로 한 일

헷갈리기 쉬워서 남겨둔다. 세 가지는 서로 다른 대상이다.

| 대상 | 무슨 일이 있었나 |
|---|---|
| 로컬 개인키 `~/.ssh/id_ed25519` | **손대지 않음.** gh가 만든 파일 그대로 |
| GitHub 등록 레코드 | **삭제 후 재등록.** 같은 공개키 + 새 제목 |
| 이전 RSA 키 | **영구 삭제.** ①②와 무관한 별개의 키 |

GitHub의 SSH key는 (공개키 + 제목) 한 쌍의 레코드이고 제목 수정 API가 없다. 열쇠는 그대로
두고 명부의 이름표만 다시 쓴 것 — 키를 새로 깎은 게 아니므로 로컬 설정은 그대로 유효하다.

**메모**: GitHub 제목은 계정 쪽 라벨일 뿐 로컬 키 파일에는 기록되지 않는다. 공개키 맨 뒤의
comment 필드(보통 `user@host`)는 그와 별개이고, gh가 만든 키는 이 자리가 비어 있다
(`ssh-keygen -lf`가 `no comment`로 표시). 인증에는 영향 없음.

---

## 7. Google Chrome 설치 ✅

```bash
brew install --cask google-chrome
```

Chrome 151.0.7922.138 → `/Applications/Google Chrome.app`

**메모**
- `--cask`는 GUI 앱용. formula(CLI 도구)와 네임스페이스가 다르다.
- Chrome 캐스크는 sudo가 필요 없다(.app을 옮기기만 함). pkg 인스톨러를 쓰는 일부 캐스크는
  비밀번호를 요구한다.
- 기본 브라우저 지정은 CLI로 완결되지 않는다. macOS가 시스템 확인 창을 띄우므로 마지막
  클릭은 사람이 해야 한다. Chrome 첫 실행 시 직접 물어보는 게 가장 간단.
  (시스템 설정 > 데스크탑 및 Dock > 기본 웹 브라우저 에서도 변경 가능)

---

## 8. 디스플레이 스케일링 — "추가 공간" ✅

14인치급 작은 화면을 쓰므로, 화면에 들어가는 정보량을 최대로 올린다.
(시스템 설정 > 디스플레이 > 추가 공간 과 동일한 결과)

### GUI 없이 CLI로 처리

```bash
brew install displayplacer
displayplacer list          # screen id와 가능한 모드 확인
```

이 맥의 출력:

```
Persistent screen id: 37D8832A-2D66-02CA-B9F7-8F30A301B230
Type: MacBook built in screen
  mode 0: res:960x600   scaling:on
  mode 1: res:1024x640  scaling:on
  mode 2: res:1280x800  scaling:on   ← 기본값
  mode 3: res:1440x900  scaling:on   ← 설정 전 상태
  mode 4: res:1680x1050 scaling:on   ← "추가 공간"
```

적용:

```bash
displayplacer "id:37D8832A-2D66-02CA-B9F7-8F30A301B230 res:1680x1050 hz:60 color_depth:8 scaling:on origin:(0,0) degree:0"
```

### 주의: 해상도 값은 기종마다 다르다

**다음 맥에서 이 명령을 그대로 복사하면 안 된다.** screen id도 다르고 모드 목록도 다르다.
반드시 `displayplacer list`로 확인한 뒤 **가장 큰 `scaling:on` 모드**를 고를 것.
그게 "추가 공간"에 해당한다.

| 기종 | 물리 해상도 | "추가 공간" |
|---|---|---|
| 13" M1 MBP (MacBookPro17,1) — **이 맥** | 2560x1600 | 1680x1050 |
| 14" M1 Pro/Max | 3024x1964 | 1800x1169 |

**메모**
- `scaling:on` = HiDPI(레티나) 렌더링. 논리 해상도만 넓어지고 글자는 선명하게 유지된다.
  픽셀이 늘어난 게 아니라 UI 요소가 작아져서 정보 밀도가 올라가는 것.
- `scaling:off` 모드를 고르면 진짜 저해상도가 되어 글자가 뭉갠다. 반드시 `on`으로.
- 재부팅 후에도 유지되는지 확인할 것. 되돌아간다면 시스템 설정에서 한 번 지정해두면 된다.
- `displayplacer`는 외부 모니터 배치까지 스크립트로 재현할 수 있어서, 도킹 환경을 쓰게 되면
  그때 다시 쓸모가 있다.

---

## 9. Rectangle (창 배치) ✅

```bash
brew install --cask rectangle
```

Rectangle 0.98. 설치 후 **손쉬운 사용 권한**을 켜야 동작한다
(시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용 > Rectangle). [`grant-permissions.sh`](grant-permissions.sh)가 켜고 앱을 다시 띄운다(2026-12-29).

첫 실행 시 단축키 프리셋을 묻는다 → **권장 설정** 선택.

### 함정: "macOS 타일 정리 기능과 충돌" 창 (2026-11-17, 두 번째 맥에서 발견)

손쉬운 사용 권한을 켜고 Rectangle을 다시 띄우면, 화면 가장자리 드래그 정렬이 Rectangle과
macOS 양쪽에서 켜져 있다며 셋 중 하나를 고르라는 창이 뜬다
(macOS의 기능 끄기 / Rectangle의 기능 끄기 / 무시).

→ **드래그 정렬은 macOS, 단축키는 Rectangle.** macOS 쪽이 애니메이션이 자연스럽다.

```bash
defaults write com.knollsoft.Rectangle windowSnapping -int 2      # Rectangle 드래그 끔
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool true
defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool true
defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool true
```

**⚠️ `windowSnapping`은 3상태 값이다 (0=미설정, 1=켬, 2=끔).** `-bool false`로 쓰면 0(미설정)이
되어 Rectangle이 "켜짐"으로 취급하고, **실행할 때마다 macOS의 위쪽 가장자리 타일링
(`EnableTopTilingByEdgeDrag`)을 조용히 0으로 꺼버린다.** 바이너리 문자열
"Automatically disabling macOS top edge tiling to resolve conflict"로 확인했고,
`-int 2`로 바꾸자 재실행 후에도 값이 유지됐다.

`rectangle.sh`가 이 값을 미리 써서 충돌 창이 뜨지 않게 한다.
(Spectacle 프리셋은 2018년 단종된 이전 앱의 배열을 재현한 것으로, 조합키가 ⌥⌘ 기반이라
앱 단축키와 충돌이 잦다. 그 앱을 쓰던 사람의 손버릇 보존용.)

### 단축키 배열 — 권장 설정 + 커스텀 6개

> **2026-11-17 장애: Rectangle 단축키가 전부 안 먹음.** 원인은 로그인 항목 미등록이었다.
> macOS 26.7.3 업데이트 재부팅 뒤 Rectangle 프로세스가 아예 없었다 (로그인 항목: Ghostty, Hidden Bar, Stats뿐).
> 손쉬운 사용 권한은 살아 있었다 → `open -a Rectangle` 후 ⌃⌥← 로 Finder 창이 왼쪽 절반(0,30,840,1050)으로 감 = 정상.
> 조치: 로그인 항목 등록 + `rectangle.sh`에 등록 단계 추가. System Events로 등록하면 "앱 백그라운드 활동 —
> System Events" 알림이 한 번 뜬다(정보성, 처리 불필요).
> 교훈(Claude): 재부팅 뒤 점검에서 "창/알림"만 보지 말고 상주 앱(Rectangle·Stats·Hidden Bar·Ghostty)이 실제로 떠 있는지 `pgrep`으로 확인.

**실행: [`scripts/rectangle.sh`](scripts/rectangle.sh)** (설치 + 설정 자동화)

키보드 위치가 곧 의미가 되게 배치한다:

```
  E        T        ← 1/4 계열
  D        F        ← 1/3 계열
 (왼쪽 작은 조각)  (오른쪽 큰 나머지)
```

| 키 | 액션 | 조합 |
|---|---|---|
| ⌃⌥D | 처음 1/3 | **1/3 + 2/3** |
| ⌃⌥F | 마지막 2/3 | |
| ⌃⌥E | 첫번째 1/4 | **1/4 + 3/4** |
| ⌃⌥T | 마지막 3/4 | |
| ⌃⌥⌘C | 가운데 절반 | 1/4 + **1/2** + 1/4 |

### 핵심: 자리마다 키를 배정할 필요가 없다

Rectangle은 **같은 단축키를 반복하면 붙는 모서리는 고정한 채 폭이 순환**한다
(`SubsequentExecutionMode` / `selectedCycleSizes`, 기본 활성).

즉 오른쪽 1/4이 필요하면 ⌃⌥T를 반복해서 3/4에서 계속 줄이면 된다.
`네번째 1/4`, `가운데 1/3` 같은 절대 위치 액션에는 키를 배정하지 않고 **일부러 비운다.**
**외울 키는 D/F/E/T 넷뿐이다.**

### 권장 설정 프리셋과의 차이 6개

권장 설정을 그대로 쓰면 안 되고, 아래 6개를 바꿔야 위 배열이 된다:

| 액션 (plist 키) | 권장 설정 기본값 | 설정값 |
|---|---|---|
| 마지막 2/3 `lastTwoThirds` | ⌃⌥T | **⌃⌥F** |
| 첫번째 1/4 `firstFourth` | (없음) | **⌃⌥E** |
| 마지막 3/4 `lastThreeFourths` | (없음) | **⌃⌥T** |
| 가운데 절반 `centerHalf` | (없음) | **⌃⌥⌘C** |
| 가운데 1/3 `centerThird` | ⌃⌥F | **비움** |
| 마지막 1/3 `lastThird` | ⌃⌥G | **비움** |
| 처음 2/3 `firstTwoThirds` | ⌃⌥E | **비움** |
| 가운데 2/3 `centerTwoThirds` | ⌃⌥R | **비움** |

E·F·T가 기본값에서 다른 액션에 물려 있어서, **비우는 작업과 지정하는 작업이 짝을 이룬다.**

### plist 조작 방법

```bash
# 반드시 종료 상태에서. 실행 중이면 종료할 때 메모리 내용으로 덮어쓴다.
killall Rectangle

defaults write com.knollsoft.Rectangle alternateDefaultShortcuts -bool true  # 권장 설정 프리셋
defaults write com.knollsoft.Rectangle subsequentExecutionMode -int 1        # 크기 순환

# 지정: keyCode + modifierFlags
defaults write com.knollsoft.Rectangle lastTwoThirds -dict keyCode -int 3 modifierFlags -int 786432

# 비움: 빈 dict
defaults write com.knollsoft.Rectangle centerThird -dict

open -a Rectangle
```

| 값 | 의미 |
|---|---|
| `786432` | ⌃⌥ |
| `1835008` | ⌃⌥⌘ |
| `917504` | ⌃⌥⇧ |
| keyCode | D=2 F=3 C=8 E=14 T=17 U=32 I=34 J=38 K=40 / ←123 →124 ↓125 ↑126 |

**메모** — Rectangle의 액션은 전부 **절대 위치**다. 앱 바이너리에서 확인한 액션 목록:

```
firstThird centerThird lastThird / firstTwoThirds centerTwoThirds lastTwoThirds
firstFourth secondFourth thirdFourth lastFourth / firstThreeFourths centerThreeFourths lastThreeFourths
```

`nextThird` / `previousThird` 처럼 **위치를 순환시키는 액션은 없다.** 순환은 오직 "크기"
축에서만 일어난다. 원조 Spectacle 앱에는 위치 순환이 있었지만 Rectangle은 그걸 구현하지
않았고, Spectacle 프리셋도 조합키만 바꿀 뿐 액션은 Rectangle 것을 쓴다.

---

## 10. 전원 관리 — 잠들지 않게 ✅

**실행: [`scripts/power-keep-awake.sh`](scripts/power-keep-awake.sh)**

Claude Code 세션과 원격 개발 연결을 계속 띄워두려면 필수. 기본값이 **AC 전원에서도
`sleep 1`(유휴 1분)** 이라 세션이 계속 끊긴다.

**방침: 전원 소스와 무관하게 절대 잠들지 않는다. 화면만 꺼진다.**

### 설정 전후

```
                    전      후
SleepDisabled      (없음) →  1     ← 뚜껑 닫아도 안 잠듦 (전역)
AC     sleep         1   →  0
       displaysleep 10   → 60     ← 잠금 화면 설정과 연동 (19번)
배터리 sleep         1   →  0     ← 배터리에서도 안 잠듦
       displaysleep  2   → 30
```

```bash
sudo pmset -a sleep 0            # -a = 전원 소스 무관
sudo pmset -a disablesleep 1     # 뚜껑 닫기까지 차단
sudo pmset -c displaysleep 60    # 화면은 꺼진다 (AC 60분 / 배터리 30분)
sudo pmset -b displaysleep 30
pmset -g custom                  # 확인
```

### GUI 경로와, pmset을 쓰는 이유

시스템 설정 > 배터리 > 옵션... > **"디스플레이가 꺼져 있을 때 전원 어댑터 사용 시
컴퓨터를 자동으로 잠자지 않게 하기"** 가 AC의 `sleep 0`에 해당한다.

**단 이 토글은 Touch ID 인증을 요구하고, AC에만 적용되며, 뚜껑 닫기는 못 막는다.**
그래서 GUI로는 목표를 달성할 수 없다. `pmset`이 유일한 경로다.

### 뚜껑 닫기 — `disablesleep`

위의 `sleep 0`은 **유휴 잠자기만** 막는다. 뚜껑을 닫으면 여전히 잠든다.
`caffeinate`도 마찬가지로 유휴만 막을 뿐 뚜껑은 못 막는다.

뚜껑까지 막는 건 이것 하나다:

```bash
sudo pmset -a disablesleep 1
pmset -g | grep SleepDisabled     # → SleepDisabled  1
```

**`man pmset`에 문서화되어 있지 않다.** 그래서 man에서 검색해도 안 나오지만 동작하며,
결과는 `pmset -g`의 `SleepDisabled` 키로 확인된다. 외장 디스플레이 없이도 뚜껑을 닫은 채
계속 돌릴 수 있다.

`/Library/Preferences/com.apple.PowerManagement.plist`에 저장되므로 재부팅해도 유지된다.

### ⚠️ 대가: 가방에 넣을 때

배터리에서도 잠들지 않으므로, 뚜껑을 닫고 가방에 넣으면 밀폐 공간에서 계속 돌면서
발열하고 배터리가 마른다. **의도한 동작이지만 이동 시에는 대가가 있다.**

토글을 만들어뒀다:

```bash
scripts/power-keep-awake.sh off      # 이동 전 — 잠자기 복구
scripts/power-keep-awake.sh on       # 책상 복귀 후
scripts/power-keep-awake.sh status   # 현재 상태
```

sudo 캐시가 있으면 그대로 쓰고, 없으면 GUI 인증 창을 띄운다
(`osascript ... with administrator privileges`). Claude는 비밀번호를 입력하지 않으므로
이 창에 사람이 입력한다 — 대신 창을 띄우는 것까지는 Claude가 한다.

### 임시로만 막고 싶을 때

설정을 건드리지 않는 방법:

```bash
caffeinate -is        # Ctrl+C 하면 원상복구
caffeinate -is <명령>  # 그 명령이 도는 동안만
```

단 위에 적었듯 **뚜껑 닫기는 못 막는다.** 유휴 잠자기 전용이다.

---

## 11. 알림 — 전부 끄고, 받을 앱만 켜기 ✅

**실행: [`scripts/notifications.sh`](scripts/notifications.sh)** (예전 이름 `notifications-off.sh`)

방침: 보안에 치명적인 것이 아니면 알림은 전부 끈다. **Claude·Orca·ChatGPT(데스크탑 앱)는 켜 두고, 업무용 PC는 Slack·WORKS·LINE도 켠다.**
처음 세팅 때만이 아니라 **수시로 조정 요청이 올 수 있다.** 앱 하나만 바꿀 때는 `on`/`off`를 쓴다.

```bash
scripts/notifications.sh list            # 지금 상태만 보기
scripts/notifications.sh on Slack LINE   # 이 앱만 켬
scripts/notifications.sh off Notion      # 이 앱만 끔
scripts/notifications.sh                 # 기준대로 전부 맞춤
scripts/notifications.sh iphone          # iPhone 미러링 알림만 끔
```

기준은 `~/.config/nounique-settings/notifications.conf`에서 바꾼다. `NOTIFY_ON`은 켤 앱, `NOTIFY_LEAVE`는 건드리지 않을 앱(회사 보안 프로그램 등).

### iPhone 미러링 알림 끄기 (2027-01-01)

휴대폰 알림이 맥에도 겹쳐 뜨지 않게 시스템 설정 > 알림의 **iPhone으로부터의 알림 허용**을 끈다. 기준대로 맞출 때 같이 처리한다.

- 이 항목은 iPhone 미러링을 연결하기 전에는 보이지 않았다. **연결한 뒤 `scripts/notifications.sh iphone`을 한 번 실행한다.**
- ⚠️ 항목이 없을 때 건너뛰는 것까지만 확인했다. 실제로 끄는 동작은 연결된 맥에서 확인할 것.

### 새로 깐 Orca는 알림 화면을 한 번 열어야 목록에 생긴다 (2027-01-01)

실행만으로는 "목록에 없음"이었다. Orca 설정(`⌘,`) > 알림 화면을 열면 macOS에 알림을 요청하고, 그 뒤 `scripts/notifications.sh on Orca`로 켤 수 있다.

### 업무용 PC: 앱 안에서 정하는 기준 (2026-12-30)

macOS에서 켜는 것과 별개로, 무엇에 알림이 올지는 각 앱 안에서 정한다. **앱 안의 기준을 먼저 바꾸고 macOS 알림을 켠다.**
단 WORKS는 macOS 알림이 꺼져 있으면 방별 설정 창이 안 떠서 macOS를 먼저 켠다.

| 앱 | 기준 | 하는 법 |
|---|---|---|
| Slack | 멘션과 DM만 | Preferences > Notifications > What to notify you about = **Mentions and direct messages**, **Thread replies 끔**. 로그 채널은 **음소거**한다(아래). DM만 따로 빼는 항목은 없다. 계정 설정이라 휴대폰에도 적용될 수 있다 |
| LINE | 참여한 채팅 모두 | 설정 > 알림: 알림 배너·새로운 대화 수신 시 알림 켬. macOS 알림이 꺼져 있으면 왼쪽 아래 스피커가 음소거로 보인다 |
| WORKS | 고정한 방과 5명 이하 방, 1:1은 **모든 메시지** / 나머지 단체방은 **멘션된 메시지** | 방 오른쪽 클릭 > 알림 설정. 전체 설정이 없어 방마다 바꾼다 → [`tools/works-group-alerts.swift`](tools/works-group-alerts.swift) |

- Slack 로그 채널 음소거 (2026-12-31): 새 메시지가 와도 채널 이름이 굵어지지 않는다. 채널 오른쪽 클릭 > Mute channel.
  먼저 Preferences > Home > Sidebar Organization의 **Hide muted channels from your sidebar를 끈다.** 켜져 있으면 메뉴가
  "Mute and hide"로 나오고 음소거한 채널이 목록에서 사라진다.
- Slack에 채널별 자동 스크롤 설정은 없다. 여는 위치는 Preferences > Mark as read에서 모든 채널에 한꺼번에 정한다(바꾸지 않음).
- WORKS에 새 단체방이 생기거나 고정을 바꾸면 도구를 다시 돌린다. 방 하나에 2~3초, 목록을 읽는 데 10초쯤 걸린다.
- WORKS 방 제목 옆 스피커 표시가 "멘션된 메시지" 상태다.
- WORKS 오른쪽 클릭 메뉴에는 "나가기"도 있다. 좌표만 믿고 누르지 말고 항목 이름을 확인할 것(도구는 이름으로 찾는다).
- **Claude**: 세 앱 모두 화면을 써야 한다. 사용자가 작업 중이면 먼저 물어볼 것.

### 처음 세팅 때 (개인용)

13개 앱 전부 `알림 허용` 해제:
나의 찾기 · 메시지 · 스크린 타임 · 지갑 · 팁 · 홈 · Claude · FaceTime · Finder ·
Game Center · Google Chrome(2개) · Kerberos

### CLI가 없다 — GUI 자동화가 유일한 경로

알림 설정에는 `defaults`로 건드릴 수 있는 공개 경로가 없다.

- 예전에 쓰이던 `~/Library/Preferences/com.apple.ncprefs.plist`는 **macOS 26에 존재하지
  않는다**(확인함). `defaults read com.apple.ncprefs`도 빈 결과.
- 저장 위치·형식이 문서화되어 있지 않다.

그래서 접근성 API로 시스템 설정 UI를 직접 조작한다. **0번 항목의 손쉬운 사용 권한이 필수.**

### UI 자동화에서 막혔던 지점들

| 문제 | 해결 |
|---|---|
| 앱 목록 버튼에 이름이 없음 (`name = missing value`, 자식 요소도 없음) | 이름을 미리 읽지 않고 **인덱스로 열어** 상세 화면에서 앱 이름을 읽는다 |
| 목록 그룹의 인덱스가 불안정 | "버튼이 5개 넘게 든 그룹"으로 **탐색해서** 찾는다 |
| `⌘[` 뒤로가기가 루프 안에서 실패 | 툴바의 `뒤로` 버튼(`button 1 of group 1 of group 1 of toolbar 1`)을 클릭 |
| 사이드바 `알림` 재선택으로 복귀 시도 → 무반응 | 이미 선택된 항목이라 이동이 일어나지 않음. 위와 동일하게 처리 |
| 창 제목이 바뀌면 미리 잡아둔 버튼 참조가 무효화 | 루프 안에서 **매번 새로 조회** |
| AppleScript `set before to ...` 구문 오류 | `before`는 예약어. 변수명 변경 |

### 하위 설정은 건드릴 필요 없다

`알림 허용`을 끄면 하위 항목이 전부 `enabled=false`가 되어 적용되지 않는다.
메시지 앱에서 확인한 값:

```
[알림 허용] value=0 enabled=true
[긴급한 알림] value=1 enabled=false   ← 값은 남아 있지만 비활성
[중요한 알림] value=1 enabled=false
[배지/사운드/요약] value=1 enabled=false
```

목록에서 메시지 부제가 "중요"로 보이는 건 저장된 값의 잔상이다. 실제로는 꺼져 있다.

### 남는 것: "앱 백그라운드 활동" 알림

`'GoogleUpdater' 앱은 백그라운드에서 실행될 수 있습니다` 류의 알림은 **앱 목록에 없다.**
macOS의 백그라운드 항목 관리가 보내는 시스템 알림이고, **백그라운드 항목이 새로 등록될 때만**
뜬다. 설치 작업 중에 몰려 보였을 뿐 상시로 뜨는 게 아니다.

없애려면 시스템 설정 > 일반 > 로그인 항목 및 확장 프로그램 에서 해당 항목 자체를 끄는
방법뿐인데, GoogleUpdater를 끄면 **Chrome 자동 업데이트가 멈춘다.** 보안 업데이트가 걸려
있으므로 권하지 않는다.

**메모**: 새 앱을 설치하면 알림이 켜진 채로 목록에 추가된다. 스크립트는 멱등하므로
앱을 설치한 뒤 다시 실행하면 된다.

### 이미 화면에 떠 있는 배너는 따로 지워야 한다

**실행: [`scripts/notifications-clear.sh`](scripts/notifications-clear.sh)**

설정을 끄는 것은 "앞으로 올 알림"에만 적용된다. 이미 전달되어 우측 상단에 쌓인 배너는
그대로 남는다. 알림 스타일이 "알림(Alerts)"인 항목은 직접 닫기 전까지 사라지지 않는다.

배너의 접근성 경로:

```
NotificationCenter 프로세스
└ window 1  (전체 화면 크기 1680x1050 — 이게 배너 컨테이너)
  └ group 1 → group 1 → scroll area 1 → group 1
    └ group  ← 배너 하나당 group 하나
```

같은 프로세스에 180x180짜리 window가 여러 개 더 있는데 그건 **위젯**이다(날씨 등).
크기로 구분할 것.

**⚠️ 배너 개수에 따라 트리 구조가 달라진다:**

```
여러 개: scroll area → group(컨테이너) → group, group, ...   ← 각각이 배너
한 개  : scroll area → group                                  ← 이게 곧 배너
```

개수만 세는 코드는 배너가 1개일 때 0으로 오판한다. **"static text를 직접 가진 group"** 을
배너로 판정해야 한다.

닫기(X) 버튼은 **마우스를 올려야 AX 트리에 나타난다** (호버 전 `buttons=0` 확인).
`cliclick`으로 배너 중앙에 호버한 뒤 `click button 1`을 호출한다.

`killall NotificationCenter`로는 **지워지지 않는다.** DB에 남아 있어 재표시된다.

**백그라운드 데몬으로 만들 수 없다.** 호버가 필요해서 마우스를 움직여야 하고, 그러면
사용자의 커서를 뺏는다. 작업을 마칠 때 한 번씩 호출하는 용도로 쓴다.

### 자기 자신이 알림을 만든다

`key-remap.sh`가 등록하는 LaunchAgent(`com.nounique.keyremap`) 때문에
`'hidutil' 앱은 백그라운드에서 실행될 수 있습니다` 알림이 떴다.
**LaunchAgent를 등록하면 그 직후 배너가 하나 생긴다.** 등록 후에는 이 스크립트를 같이 돌릴 것.

**메모** — AppleScript에서 숫자를 `&`로 이으면 문자열이 아니라 리스트가 된다.
좌표를 셸로 넘길 때 `(cx as string) & " " & (cy as string)` 처럼 명시적으로 변환해야 한다.
이걸 놓쳐서 좌표가 깨졌었다.

---

## 12. 키 리매핑 — Caps Lock → Esc, 우측 ⌘ → 한/영 ✅

**실행: [`scripts/key-remap.sh`](scripts/key-remap.sh)** (`on` / `off` / `status`)

| 키 | 결과 |
|---|---|
| Caps Lock | Esc |
| 우측 Command | 한/영 전환 |

### Karabiner-Elements를 쓰지 않았다

이 두 매핑만 필요하다면 과하다 — 드라이버 확장(시스템 확장) 승인, 입력 모니터링 권한,
백그라운드 데몬 두 개가 따라온다. macOS 내장 `hidutil`은 **권한 승인이 하나도 없다.**

### 2단계 구성

```bash
# 1) 물리 키 → 다른 키 코드
hidutil property --set '{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029},
  {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x70000006D}
]}'

# 2) F18을 "이전 입력 소스 선택"(hotkey id 60)에 지정
#    parameters = (문자, 가상키코드, 수식키플래그)
#    65535=문자없음, 79=F18 가상키코드, 8388608=0x800000 Function 플래그
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '...'
```

HID usage 코드 (`0x7000000xx` = Keyboard/Keypad page):

| 코드 | 키 | 코드 | 키 |
|---|---|---|---|
| `0x39` | Caps Lock | `0x29` | Escape |
| `0xE7` | Right GUI (⌘) | `0x6D` | F18 |
| `0x90` | LANG1 (한/영) | `0x91` | LANG2 (한자) |

### 함정: LANG1은 동작하지 않았다

처음엔 우측 Command → **LANG1**(한국어 키보드의 물리 한/영 키가 보내는 코드)로 시도했다.
되면 가장 깔끔한 방법이다 — 물리 한/영 키와 완전히 동일해지고 단축키 지정이 필요 없다.

**hidutil 매핑은 적용됐지만 macOS가 LANG1을 입력 소스 전환으로 받아주지 않았다.**
(같은 명령으로 넣은 Caps Lock → Esc는 정상 동작 → hidutil 자체는 문제 없음이 확인됨)

그래서 아무 데도 쓰이지 않는 **F18**로 우회했다. 입력 소스가 ABC와 두벌식 둘뿐이라
"이전 입력 소스 선택"이 곧 한/영 토글이 된다.

### 재부팅 대응

`hidutil` 설정은 메모리에만 남는다. LaunchAgent `com.nounique.keyremap`을 만들어
로그인 시 재적용한다(`RunAtLoad`). 스크립트의 `on`이 등록까지 처리한다.

`symbolichotkeys`는 파일에 저장되지만 **완전히 반영되려면 로그아웃이 필요할 수 있다.**

**두 번째 맥(2026-11-17)에서 실제로 걸렸다** — 매핑·단축키 값이 다 들어가 있는데 우측 ⌘가 아무 일도
안 했다. 로그아웃 대신 아래 명령으로 즉시 반영됐고, `key-remap.sh`에 넣었다:

```bash
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
```

**메모**
- ⚠️ 우측 Command는 더 이상 수식키가 아니다. `⌘C` 등은 좌측 Command만 동작한다.
- 단축키 GUI 지정을 자동화할 때: 단축키 칸을 **더블클릭**하면 편집 모드가 되고,
  `osascript -e 'tell application "System Events" to key code 79'` 로 F18을 보내면 기록된다.

### 별개 이슈: 한글 조합 중 ⌘A가 한 번에 안 먹는다

**이 변경과 무관하다.** 좌측 Command는 건드리지 않았다.

한글은 조합형이라 `한` 한 글자를 치는 중에도 ㅎ→하→한 으로 조합이 진행된다. 이때 오는 키
이벤트를 **입력기가 먼저 가로채 조합을 확정하는 데 소비**하므로, 첫 `⌘A`가 먹히고 두 번째가
앱에 전달된다. macOS 기본 한글 입력기의 오래된 동작이고 설정으로 끌 수 없다.

구분법: 조합 중이 아닐 때나 영문 입력 상태에서는 항상 한 번에 동작한다.

해결하려면 입력기 교체(구름 입력기 `brew install --cask gureumkim`)뿐인데, Apple 두벌식을
입력 소스에서 빼야 F18 토글이 깨지지 않는다(3개를 순환하게 됨).
→ 이번엔 그냥 두기로 함.

### 추가: 한/영 전환이 가끔 늦는 문제 — 한글 입력기 App Nap 끄기 ✅

증상: 우측 ⌘(F18)로 한/영을 바꿀 때 가끔 반응이 늦다. 한동안 전환을 안 하다가 처음 누를 때 특히 그렇다.

원인(커뮤니티 진단): macOS가 쓰지 않는 한글 입력기를 App Nap으로 재우고, 전환할 때 깨어나는 동안 늦다.
F18 방식 자체의 문제는 아니다. ([클리앙 글](https://www.clien.net/service/board/lecture/19179255))

```bash
defaults write com.apple.inputmethod.Korean NSAppSleepDisabled -bool true   # 한글 입력기만 대상
pkill -9 -x KIM_Extension    # 새 값을 읽게 재시작. 한/영을 누르면 macOS가 다시 띄운다
```

- macOS 26에서 입력기 앱 이름은 `KoreanIM.app`(ID `com.apple.KIM-Container`)으로 바뀌었다. 하지만 실제로 도는
  프로세스는 `KoreanIM.app/Contents/PlugIns/KIM_Extension.appex`이고 ID는 여전히 `com.apple.inputmethod.Korean`이다.
- `KIM_Extension`은 일반 종료 신호(TERM)를 무시해서 `-9`가 필요하다.
- 전역(`-g`)으로 끄는 방법도 있지만 모든 앱이 안 자서 배터리를 더 먹는다.
- 효과는 사용자 체감 보고 수준이고 측정으로 검증된 건 아니다.

### 추가: 한/영 전환할 때 커서 옆에 뜨는 입력 소스 표시 끄기 ✅

App Nap을 끈 뒤에도 한/영 전환이 조금 굼뜨다고 느껴서 추가로 껐다 (2026-11-29).
macOS 14(Sonoma)부터 전환할 때마다 커서 옆에 입력 소스 표시가 애니메이션으로 뜬다.

```bash
defaults write kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled -bool false
killall TextInputMenuAgent   # 다시 읽게 재시작. 완전한 반영은 재부팅 후
```

- 메뉴 막대의 입력 메뉴 아이콘(A / 한)은 그대로 남는다.
- 되돌리기: `defaults delete kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled`
- **측정: 한/영 전환은 키를 "뗄 때" 일어난다.** F18(우측 ⌘) 키 이벤트를 합성해 입력 소스 ID가 바뀌는 시점을 쟀다.
  누르고 바로 떼면 21~33ms. 누른 채 300ms 뒤에 떼면 떼는 순간(+13~21ms)에야 바뀐다.
  macOS가 입력 소스 단축키를 길게 누르기(입력 소스 목록 띄우기)와 구분하려고 키를 뗄 때까지 기다리기 때문이다.
  → 체감 지연 = 우측 ⌘를 누르고 있는 시간. 그 사이 다음 글자를 치면 이전 입력 소스로 들어간다.
  입력 소스 표시 팝업을 꺼도 이건 그대로다. symbolichotkeys 설정으로는 누를 때 전환되게 바꿀 수 없다.
- **2026-11-20 시도: 우측 ⌘ → 한/A 키(Caps Lock) — 폐기**
  - hidutil로 우측 ⌘ → Caps Lock + "한/A 키로 ABC 입력 소스 전환". 단축키를 안 거치니 빠를 거라 봤다.
  - 짧게 치면 씹힘 → `CapsLockDelayOverride=0`으로 줄였지만, **Shift를 누른 채 누르면 전환이 안 된다.**
    빠르게 칠 때 한/영 직후 대문자를 치려고 Shift를 먼저 누르는 경우에 씹혔다. 한/A 키는 단독일 때만 전환된다.
  - 되돌림: 매핑은 우측 ⌘ → F18로 복귀, `TISRomanSwitchState` 삭제, `CapsLockDelayOverride`는 스크립트에서 제거.
    (hidutil로는 이 값을 "미설정"으로 못 돌린다. 메모리 값이라 재부팅하면 기본값으로 돌아온다.)
- **2026-11-20 해결: NoUnique-KeyMap — F18을 누르는 순간 전환하는 작은 프로그램**
  - 소스 [`config/nounique-keymap/NoUnique-KeyMap.swift`](config/nounique-keymap/NoUnique-KeyMap.swift). `key-remap.sh`가 빌드해서
    `~/Library/Application Support/NoUnique-KeyMap/NoUnique-KeyMap.app`에 두고 LaunchAgent(`com.nounique.keymap`, KeepAlive)로 상주시킨다.
  - **동작 (최종판)**
    1. 이벤트 탭(능동)으로 실제 F18 keyDown을 받으면 그 키를 삼키고, **fn 플래그가 붙은 F18 down+up을 바로 만들어 보낸다.**
       → macOS 단축키(id 60)가 키를 뗄 때까지 기다리지 않고 "지금" 전환한다. 만든 이벤트에는 Shift가 없으니 Shift를 누른 채여도 맞는다.
       (단축키 수식키 값 8388608 = 0x800000 = fn. 플래그 없이 보내면 단축키와 안 맞아 아무 일도 안 일어난다 — 첫 시도에서 16번 중 15번 실패)
    2. 전환이 끝날 때까지(입력 소스가 목표와 같아질 때까지, 최대 150ms) 뒤이어 들어온 키를 붙잡았다가 순서대로 다시 보낸다.
       다시 보낸 키가 탭을 다시 지날 때까지 새 키도 붙잡아 순서를 지킨다(안 그러면 `kKkkk`처럼 뒤섞였다). 0.3초 안에 안 돌아오면 풀어 준다.
    3. 실제 F18 keyUp과 키 반복은 삼킨다(한 번 누름 = 한 번 전환).
  - macOS 단축키(id 60) = F18, **켜 둔다**(프로그램이 이걸 눌러서 전환한다). 프로그램이 꺼져 있으면 예전 방식(뗄 때 전환)으로 동작한다.
  - 권한: **입력 모니터링 + 손쉬운 사용 > NoUnique-KeyMap**. 키를 삼키고 다시 보내야 해서 둘 다 필요하다.
    [`grant-permissions.sh`](grant-permissions.sh)가 두 스위치를 켜고, 프로그램을 다시 띄우고, 이벤트 탭 마스크(0x1c00)로 동작까지 확인한다.
    사람은 확인 창에 Touch ID/암호만 넣는다. 인증 직후라면 두 번째 스위치는 다시 묻지 않는다(2026-12-29 확인).
    "앱 백그라운드 활동 — NoUnique-KeyMap" 알림도 한 번 뜬다(정보성).
  - Caps Lock → Esc는 hidutil에 그대로 둔다(키보드 단계 치환이라 프로그램이 죽어도 동작).
  - **원인 측정 (2026-11-20).** 테스트용 창을 띄우고 키를 보내면서, 글자마다 그 앱이 실제로 쓴 입력 소스를 기록했다.
    - (a) 전환 신호 뒤 앱의 입력 소스가 바뀌기까지 15~20ms 걸린다. 그 사이 친 글자는 이전 언어로 찍힌다 → 2번(붙잡기)으로 해결.
    - (b) 백그라운드 프로그램이 `TISSelectInputSource`로 직접 바꾸면 메뉴 막대와 앱의 입력 소스는 "한"인데 **한글 입력기가 앱에 붙지 않아
      영문이 그대로 찍히는 경우**가 한글 전환 8번 중 2~5번 나왔다(Shift와 무관). macOS 단축키 경로로 바꾸면 한 번도 없었다 → 1번(단축키를 대신 누름)으로 해결.
    - (c) 처음 판(직접 전환 + 1.5초 동안 목표와 다르면 다시 고르기)의 "다시 고르기"가 오히려 다른 전환을 되돌려 번갈아 실패를 만들었다 → 없앰.
      앞서 "macOS가 전환을 가끔 되돌린다"고 본 것은 이 재선택과 (b)가 겹쳐 보인 것이었다.
  - **검증: 실패 0/64.** 줄마다 (Shift)+F18 → 0~30ms 뒤 글자 5개를 치고, 찍힌 글자·앱 입력 소스·이전 줄과의 전환 여부를 비교했다.
    Shift 번갈아 16, Shift 없이 16, 항상 Shift 16, 더 빠르게 16 — 모두 성공. (예전 방식은 같은 테스트에서 8~16/16 실패)
  - **⚠️ 다시 빌드하면 권한을 다시 받아야 한다.** ad-hoc 서명이라 빌드마다 서명값(cdhash)이 바뀌는데, macOS는 권한을 이름 + 그때 서명값으로 기억한다.
    - 설정 화면은 이름만 보고 "켜짐"으로 보여 주지만 새 빌드는 거부된다. 항목이 이미 있어서 권한 요청 창도 안 뜬다.
    - 이때 탭은 만들어지지만 **수식키만 받고 일반 키는 빠진 채**(마스크 0x1000, 정상은 0x1c00)라 아무 일도 안 하고, 한/영은 예전 방식으로만 바뀐다.
    - 해결: 두 항목을 지우고 다시 켠다. 이 앱 항목만 지우는 명령:
      `tccutil reset ListenEvent com.nounique.keymap; tccutil reset Accessibility com.nounique.keymap`
    - **권한을 켠 뒤 프로그램을 다시 띄워야 한다.** 실행 중인 프로세스는 권한이 바뀐 것을 알아채지 못한다:
      `launchctl kickstart -k gui/$(id -u)/com.nounique.keymap`
    - 소스가 바뀔 때만 다시 빌드한다(`source.sha256` 비교).
  - 빌드 버그: 빌드 기록(`source.sha256`)을 앱 번들 안에 두면 두 번째 `codesign`이 "code object is not signed
    at all — In subcomponent: source.sha256"로 실패했다 → 번들 밖(`~/Library/Application Support/NoUnique-KeyMap/`)에 둔다.
  - ⚠️ 측정할 때 가짜 키(F18)를 보내면 사용자가 치던 글의 한/영이 바뀐다. 사용자에게 알리고 손을 뗀 상태에서만 돌린다.
- 출처: [macos-defaults](https://macos-defaults.netlify.app/keyboard/toggle-language-indicator.html),
  [Apple 커뮤니티](https://discussions.apple.com/thread/255161577)

---

## 13. 메뉴 막대 — 배터리 백분율 표시 ✅

**실행: [`scripts/menubar.sh`](scripts/menubar.sh)**

```bash
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true
defaults write com.apple.controlcenter BatteryShowPercentage -bool true
killall ControlCenter
```

GUI 경로는 시스템 설정 > 제어 센터 > 배터리 > 백분율 보기.
`defaults`로 끝나므로 GUI 자동화가 필요 없다.

**메모**
- 제어 센터 항목은 `com.apple.controlcenter` 도메인에 있다.
- 변경 후 **`killall ControlCenter`** 를 해야 반영된다. 안 하면 값만 바뀌고 화면은 그대로다.
- `-currentHost`와 일반 도메인 양쪽에 쓴다. macOS 버전에 따라 읽는 쪽이 다르다.

---

## 14. Orca (편집기는 항상 Vim 모드) · VS Code는 선택 ✅

> **기본은 Orca다. VS Code는 선택 앱**(`Brewfile.optional`, setup.sh가 y/N으로 묻는다).
> 2026-12-29에 Orca로 대체했다가 "Orca가 있어도 필요하다"며 필수로 되돌렸고, 12-30에 Orca 내장 편집기에
> Vim 모드가 있는 것을 확인하고 다시 선택으로 바꿨다. 설치한 맥에서는 `scripts/vscode.sh`와 Dock 항목이
> 그대로 동작하고, 없으면 건너뛴다. "VS Code" 아래의 내용은 고른 맥에서만 본다.
>
> **Orca(ADE)** — `cask "stablyai/orca/orca", trusted: true`
> - 함정: Homebrew 공식 캐스크 `orca`는 이름만 같은 **Plotly 차트 도구**다. 제작사 tap 경로를 끝까지 써야 한다.
> - 서명 확인: `spctl -a -vv /Applications/Orca.app` → Notarized / Developer ID Application: Lovecast LLC (6CX3WHS9HZ)
> - Dock 위치는 Ghostty 바로 오른쪽 (17번).

### Orca 편집기는 항상 Vim 모드로 (2026-12-30)

기본값은 꺼짐이다. **새 맥마다 켠다.** 설정(`⌘,`) → 일반 → 편집기 및 Diff → **편집기 키바인딩 → Vim**.
또는 파일을 연 상태에서 편집기 오른쪽 위 `…` → **Vim 모드**. 같은 설정이고, 한 번 켜면 모든 파일에 적용되고 재시작해도 유지된다.

- 1.4.326에 들어 있다. [2026-12-12에 추가된 기능](https://github.com/stablyai/orca/pull/65094)이라 오래된 버전이면 먼저 업데이트한다.
- `defaults`나 설정 파일, `orca` CLI로 켜는 방법은 찾지 못했다 → 화면에서 켠다. 버튼이 접근성으로 읽히지 않아 스크린샷을 보고 좌표로 눌러야 한다. 앱의 DB(`profile-state.db`)를 직접 고치지 말 것.
- 되는 것: 일반 파일과 편집 가능한 diff에서 이동·입력·비주얼 모드, 검색, `:w` 저장.
- 아직 안 되는 것: `:q`·`:wq`, `jj`로 빠져나오기, `y`로 맥 클립보드에 복사(`⌘C`를 쓴다), 읽기 전용 화면, 서식 있는 마크다운 편집기, 채팅 입력창.
- 길게 눌러 반복 입력(`j` 등)은 `scripts/keyboard-repeat.sh`가 전역으로 켠다.
- 첫 실행 때 "에이전트를 어떻게 사용하시겠어요?" 안내(1/4)가 뜬다. 취향을 묻는 것이라 **나중에 설정**으로 넘겼다.
- 화면이 바뀐 직후의 첫 클릭은 자주 무시된다(커서만 올라간 상태). 누른 뒤 스크린샷으로 선택됐는지 확인하고, 아니면 한 번 더 누른다.
- **Claude가 켤 때**: 사용자가 다른 앱에 글을 쓰고 있으면 창을 앞으로 가져오지 말고 먼저 물어볼 것.

### Orca가 게이트웨이에 재연결을 퍼붓지 않게 (2027-01-02)

**실행: [`scripts/ssh-gateway.sh`](scripts/ssh-gateway.sh)** · 점프 호스트(게이트웨이)를 거쳐 원격 서버를 쓰는 맥만. 설정 파일이 없으면 건너뛴다.

서버 두 대가 같은 게이트웨이를 쓰는데, 연결이 끊기자 Orca가 둘 다 계속 다시 걸었다. 2단계 인증을 승인하는 중에도 다른 요청이 끼어들어 계정이 일시 정지됐다.

- SSH 호스트 재시도는 9번에서 멈추지만, **"원격 서버" 재연결은 30초 안팎마다 끝없이 돈다.** 1.4.329에는 끄는 설정이 없다. 호스트별 "실행할 때 재연결"은 앱을 켤 때만 해당한다.
- 그래서 Orca가 아니라 SSH 설정에서 막는다.
  - 서버 접속: 이미 열린 게이트웨이 연결로만 지나간다. 없으면 맥 안에서 바로 실패한다.
  - 게이트웨이 로그인: **터미널에서 친 것만, 한 번에 하나만.** 앱이 뒤에서 거는 것은 거절한다.

서버 이름은 **공개 레포에 적지 않는다.** 맥마다 `~/.config/nounique-settings/ssh-gateway.conf`에 둔다.

```bash
GATEWAY="gateway"                       # ~/.ssh/config의 게이트웨이 이름
GATEWAY_ALIASES="gateway.example.com"   # 같은 게이트웨이의 다른 이름 (없으면 비움)
GATEWAY_SERVERS="web0? db01"            # 게이트웨이를 거치는 서버
```

먼저 갖출 것: `~/.ssh/config` 맨 위에 `Include ~/.ssh/config.d/*.conf`, 게이트웨이에 `ControlMaster auto`·`ControlPath`·`ControlPersist yes`.

- 끊겼을 때: 터미널에서 `ssh gateway`로 한 번 로그인한 뒤 Orca에서 Connect. Orca 화면에 재연결 중이라고 떠도 게이트웨이까지는 가지 않는다.
- 차단을 건너뛰고 로그인: `ssh -o ProxyCommand=none gateway`
- 함정: ControlPersist가 켜져 있으면 ssh가 ProxyCommand의 stderr를 버린다. 안내 문구는 `/dev/tty`에 써야 보인다.
- 확인한 것: 가짜 서버로 앱 요청 18개가 모두 막히고, 로그인 중 두 번째 로그인이 막히고, 끊으면 바로 다시 로그인된다.
- ⚠️ 실제 2단계 인증 로그인과 Orca에서 실제로 끊긴 상황은 아직 확인하지 못했다.

### VS Code (선택)

**당시 [`Brewfile`](Brewfile)에 선언한 내용**(지금은 cask가 `Brewfile.optional`에 있고, 확장은 필요할 때 직접 설치한다):

```ruby
cask "visual-studio-code"
vscode "anthropic.claude-code"
```

```bash
brew bundle --file=Brewfile
```

**결과**

- Visual Studio Code 1.133.0
- `anthropic.claude-code` 2.1.233

**메모**
- `brew bundle`은 `vscode "..."` 항목을 만나면 `code --install-extension`을 대신 호출한다.
  확장도 선언으로 관리되므로 스크립트를 따로 둘 이유가 없다.
- 캐스크가 `code`와 `code-tunnel`을 `/opt/homebrew/bin/`에 링크해준다.
  VS Code 안에서 "Shell Command: Install 'code' command in PATH"를 실행할 필요가 없다.
- 확장 ID 확인: `code --list-extensions --show-versions`
- 현재 상태 확인: `brew bundle check --file=Brewfile`

### 첫 실행 온보딩 (자동 처리 가능)

VS Code를 처음 열면 세 화면이 순서대로 뜬다. 전부 GUI 클릭이라 Claude가 처리한다.

| 화면 | 처리 |
|---|---|
| `Sign in to use GitHub Copilot` | **Continue without Signing In** — 승인이 아니라 거절이라 자동 처리 가능 |
| 테마 선택 (`Make It Yours`) | 기본값 `Dark 2026` 유지 → Continue |
| `Build with AI Agents` | Get Started |

1.151.1(2026-12-29)에서는 두 화면으로 줄었다: Continue without Signing In → `Dark 2026` 확인, **Get Started**.
창이 외장 모니터에 뜨면 메인 화면으로 옮긴 뒤 누른다(음수 좌표에서는 `cliclick`이 빗나간다).

### 남는 수동 단계: Claude Code 로그인

활동 표시줄의 Anthropic 아이콘 → 로그인 방식 선택:

```
Claude.ai Subscription   ← Claude Pro / Max / Team / Enterprise 구독 (이 계정은 Max)
Anthropic Console        ← API 사용량 과금
Bedrock, Foundry, Vertex ← 서드파티 제공자
```

**계정 인증이라 사람이 해야 한다.** `gh auth login`, SSH passphrase와 같은 부류.

터미널에서 `claude`를 실행하는 방식도 동일한 계정을 쓴다.

### Codex 확장

```ruby
vscode "openai.chatgpt"   # 표시 이름은 "Codex – OpenAI's coding agent"
```

**확장 ID가 `openai.codex`가 아니라 `openai.chatgpt`다.** 표시 이름과 다르니 주의.
설치 후 확인:

```bash
code --list-extensions --show-versions
python3 -c "import json;p=json.load(open('$HOME/.vscode/extensions/openai.chatgpt-*/package.json'));print(p['displayName'])"
```

ChatGPT 계정 로그인이 필요하며 이 역시 사람이 해야 한다.

### ⚠️ GUI 자동화 사고: 최전면 앱 확인 없이 키 입력 금지

VS Code를 재로드하려고 `⌘⇧P` → "Reload Window" → Enter를 보냈는데,
**입력이 Claude 앱으로 들어가 "Ad window"라는 빈 대화가 생성됐다.**

원인: `tell application "Visual Studio Code" to activate` 가 동작하지 않았다.
**AppleScript 프로세스 이름은 `Code`다** (`Visual Studio Code`가 아님).
활성화 실패를 확인하지 않고 키를 보내서 최전면이던 다른 앱이 입력을 받았다.

**규칙: `keystroke`를 보내기 전에 반드시 최전면 앱을 검증한다.**

```bash
osascript -e 'tell application "System Events" to set frontmost of process "Code" to true'
sleep 2
FRONT=$(osascript -e 'tell application "System Events" to get name of first process whose frontmost is true')
[ "$FRONT" = "Code" ] || { echo "최전면 아님 — 중단"; exit 1; }
# 여기서부터 keystroke
```

좌표 클릭(`cliclick`)은 대상 창을 직접 찍으므로 이 문제가 없다.
**키 입력은 최전면에 종속되므로 검증이 필수다.**

덧붙여 이번 경우 재로드 자체가 불필요했다 — `code --install-extension`으로 설치하면
확장이 곧바로 활성화된다(편집기 탭 우측에 아이콘이 뜨는 것으로 확인).

---

## 15. 터미널 — Ghostty ✅

**실행: [`scripts/ghostty.sh`](scripts/ghostty.sh) / 설정: [`config/ghostty/config`](config/ghostty/config)**

Ghostty 1.3.1. 설정 파일을 **이 저장소에 두고 `~/.config/ghostty/config`로 심볼릭 링크**한다.
다음 맥에서는 저장소만 클론하면 터미널 설정이 따라온다.

### iTerm2 대신 Ghostty를 고른 이유

- **설정이 텍스트 파일 한 장.** iTerm2는 바이너리 plist라 git 관리가 고약하다.
  "다음 맥에서 재현"이 목표인 이 저장소의 방향과 맞지 않는다.
- Quick Terminal(상단에서 내려오는 창)이 기본 내장 — iTerm2의 Hotkey Window 대응
- Swift + Metal 네이티브 (Electron 기반 Hyper/Tabby와 다름)

### Quick Terminal

```
keybind = global:opt+cmd+key_t=toggle_quick_terminal
quick-terminal-position = top
quick-terminal-space-behavior = move
quick-terminal-autohide = true
```

`position`·`space-behavior`·`autohide`는 사실 기본값이지만 의도를 드러내려고 명시했다.
`space-behavior = move` 덕분에 **어느 데스크탑에 있든 현재 화면으로 따라온다.**

**이것만 기본 키바인드가 없다** — "There is no default keybind for toggling the quick
terminal." 직접 지정해야 기능이 켜진다.

### 함정 4개 — 전부 여기서 걸렸다

**① 인라인 주석을 지원하지 않는다**

```
quick-terminal-position = top   # 상단에서 내려옴     ← 오류
```

`top   # 상단에서 내려옴` 전체를 값으로 읽어 `invalid value`가 난다.
**주석은 반드시 별도 줄에 쓸 것.**

**② `+validate-config`는 오류 메시지에 "error"를 쓰지 않는다**

```
config:1:quick-terminal-position: invalid value "top   # ...", valid values are: ...
```

`grep -qi error`로 판정하면 오류를 놓친다. **종료 코드로 판정할 것** (정상 0 / 오류 1).

```bash
if OUT=$(ghostty +validate-config 2>&1); then echo 통과; else echo "$OUT"; fi
```

**③-1 Ghostty가 실행 중이어야 한다 → 로그인 항목 등록**

전역 단축키는 Ghostty 프로세스가 살아 있을 때만 동작한다. **⌘Q로 완전히 종료하면
단축키도 죽는다.** 재부팅 후 매번 손으로 실행하지 않도록 로그인 항목에 등록한다.

```bash
osascript -e 'tell application "System Events" to make login item at end \
  with properties {path:"/Applications/Ghostty.app", hidden:true}'
```

`hidden:true`라 로그인 시 창을 띄우지 않고 조용히 실행된다 — 부팅할 때마다 터미널 창이
튀어나오지 않으면서 단축키는 살아 있다.

**창만 닫는 건 괜찮다.** `quit-after-last-window-closed = false`가 macOS 기본값이라
마지막 창을 닫아도 앱은 살아 있다.

**⚠️ `macos-hidden = always`는 쓰지 않았다.** Dock/앱 전환기에서 제외하는 옵션이고
"quick-terminal 위주 사용자를 위한 것"이라 딱 맞아 보이지만, 문서에 단서가 있다:

> When the macOS application is hidden, **keyboard layout changes will no longer be
> automatic.** This is a limitation of macOS.

한/영을 쓰는 환경에서는 위험하다. Dock에 Ghostty를 고정해둔 것(17번)과도 어긋난다.

**③ 전역 단축키에는 손쉬운 사용 권한이 필요하다**

문서: "On macOS, this feature requires accessibility permissions to be granted to Ghostty.
... If the permissions are not granted, the keybind will not work."

권한이 없으면 **Ghostty가 포커스를 가졌을 때만** 동작한다(일반 키바인드로 격하).
시스템 설정 > 개인정보 보호 및 보안 > 손쉬운 사용에서 Ghostty를 켜야 한다.
**[`grant-permissions.sh`](grant-permissions.sh)가 켠다**(setup.sh 끝에서 자동 실행). 사람은 확인 창에 Touch ID/암호만 넣는다.
동작 여부는 Ghostty의 이벤트 탭(마스크 0x400)으로 판정한다. 2026-12-29에는 권한을 켜자 재시작 없이 바로 탭이 생겼다.
탭이 안 생기면 스크립트가 열린 창이 없을 때만 다시 띄운다.

**④ ★ 한글 입력 상태에서 단축키가 먹지 않는다 → 물리 키로 지정**

가장 값진 발견. 원인은 Ghostty가 아니라 **문자 기반 매칭**이다.

| 표기 | 매칭 방식 | 한글 입력 상태 |
|---|---|---|
| `t` | 유니코드 문자 | ❌ T 키가 `ㅅ`으로 변환되어 매칭 실패 |
| **`key_t`** | **물리 키 위치** (W3C `KeyT`) | ✅ 입력 소스와 무관 |

문서: "Physical keys always match with a higher priority than Unicode codepoints."
W3C 코드는 스네이크 케이스도 지원한다(`key_t` = `KeyT`).

**이건 Ghostty만의 문제가 아니다.** 한글을 쓰는 환경에서 문자 기반 단축키는 전부 같은
함정을 갖는다. 다른 도구를 설정할 때도 **물리 키 지정이 가능한지 먼저 확인할 것.**

### 폰트 — 한글이 어색하게 보이던 문제

```
font-family = "JetBrains Mono"
font-family = "D2Coding"
font-size = 13
```

`font-family`를 **여러 번 쓰면 앞에서부터 찾는 폴백 목록**이 된다.
(덮어쓰려면 `font-family = ""` 로 목록을 비운 뒤 다시 지정)

**원인**: 기본 상태에서는 이 값이 비어 있어 Ghostty 내장 JetBrains Mono만 쓰는데,
**거기엔 한글 글리프가 없다.** macOS가 임의의 폰트로 대체하면서 한글만 어색해진다.

**D2Coding을 고른 기준은 폭이다.** 네이버가 만든 한글 코딩 폰트로 **한글 글리프 폭이
영문의 정확히 2배**다. 이게 안 맞으면 터미널에서 표·정렬이 어긋난다.
터미널용 한글 폰트를 고를 때 가장 먼저 볼 조건이 이것.

**함정: 내장 폰트는 이름으로 참조할 수 없다**

`ghostty +list-fonts`에 JetBrains Mono가 나오지 않는다. 앱에 임베드된 것이라 시스템
폰트가 아니기 때문이다. **폴백 목록을 쓰려면 1순위 폰트도 시스템에 설치해야 한다.**

```bash
brew install --cask font-jetbrains-mono font-d2coding
```

대안 (마음에 안 들 경우):

| 폰트 | 특징 |
|---|---|
| D2Coding 단독 | 영문까지 D2Coding. 한글·영문 굵기가 완전히 통일된다 |
| Sarasa Mono K | Iosevka + Source Han Sans 기반. 폭 정렬 정확 |
| Noto Sans Mono CJK KR | 무난하나 다소 두껍다 |

### 외형

**컬러 테마: Ghostty 기본색** (2026-12-29). Monokai Classic을 넣어 봤다가 익숙하지 않아 되돌렸다.
바꾸려면 설정 파일에 `theme = 이름` 한 줄이면 된다. 내장 테마라 설치 직후부터 적용된다.
`ghostty +list-themes`로 미리 보며 고르고, 바꾼 뒤에는 `⌘⇧,`(메뉴 Ghostty > Reload Configuration)로 설정을 다시 읽는다.
이미 떠 있는 Ghostty는 창을 새로 열어도 예전 설정을 쓴다. Quick Terminal(⌥⌘T)도 마찬가지다.
macOS의 `ls`는 기본이 흑백이라 테마를 넣어도 티가 안 난다 → `config/zsh/zshrc`에서 `CLICOLOR=1`로 색을 켠다.

```
background-opacity = 0.5
background-blur = true
```

투명도 50%. 블러를 같이 켜는 게 중요하다 — 투명도만 높이면 뒤 내용이 그대로 비쳐
글자를 읽기 어렵다. 블러가 대비를 살려준다.

**메모**
- 설정 키/액션은 추측하지 말고 바이너리에서 확인할 것:
  `ghostty +show-config --default --docs` / `+list-actions` / `+list-themes`
- 우측 Command는 한/영 키라(12번) 단축키에는 **좌측** Command를 써야 한다.
- 캐스크가 zsh/bash/fish 자동완성과 man 페이지도 함께 링크해준다.

---

## 16. zsh 설정 — 자동완성 + 히스토리 ✅

**실행: [`scripts/zsh.sh`](scripts/zsh.sh) / 설정: [`config/zsh/zshrc`](config/zsh/zshrc)**

Ghostty와 같은 방식. 저장소에 두고 `~/.zshrc`로 심볼릭 링크한다.

### 역할 분담 — zprofile vs zshrc

| 파일 | 실행 시점 | 담당 |
|---|---|---|
| `~/.zprofile` | 로그인 시 **1회** | PATH 등 환경변수 (`brew shellenv`, 2번 항목) |
| `~/.zshrc` | 대화형 셸을 열 **때마다** | 자동완성 · 히스토리 · 별칭 · 프롬프트 |

**PATH를 `.zshrc`에 넣으면 셸을 열 때마다 중복 append 된다.** 넣지 말 것.

### 자동완성이 죽어 있던 이유

Homebrew formula들이 자동완성 파일을 설치하고(`_git` `_gh` `_brew` `_ghostty`),
`brew shellenv`가 FPATH 등록까지 해준다. **그런데 `compinit`을 부르는 곳이 없었다.**
`~/.zshrc`가 아예 없었으므로 전부 무용지물이었다.

```zsh
autoload -Uz compinit
compinit
```

### 함정: 비로그인 대화형 셸에서는 FPATH가 없다

`brew shellenv`는 `~/.zprofile`에 있고, **`.zprofile`은 로그인 셸에서만 실행된다.**

| 셸 종류 | `.zprofile` | 결과 |
|---|---|---|
| 터미널 앱이 여는 셸 (로그인+대화형) | ✅ | 정상 |
| `zsh -i` (비로그인 대화형) | ❌ | FPATH 없음 → `git` 외 전부 실패 |

`git`만 살아남는 건 zsh가 자체 `_git`을 시스템 경로에 갖고 있기 때문이다.

`.zshrc`가 스스로 보장하도록 했다. `${fpath[(I)...]}`는 일치하는 마지막 인덱스(없으면 0)라
중복 추가를 막는다:

```zsh
if [[ -d /opt/homebrew/share/zsh/site-functions ]] \
   && (( ${fpath[(I)/opt/homebrew/share/zsh/site-functions]} == 0 )); then
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi
```

### 함정: `compinit -C`는 새 자동완성을 못 찾는다

`compinit`은 fpath 전체를 훑어 느리다(수백 ms). 셸을 열 때마다 내는 비용이라
`.zcompdump`가 24시간 이내면 캐시를 쓰도록 했다.

**단 `-C`는 보안 검사뿐 아니라 "새 자동완성 함수 탐색"도 건너뛴다.**
새 도구를 설치한 직후 자동완성이 안 잡히면:

```bash
rm -f ~/.zcompdump* && exec zsh
```

### 별칭

`ll` = `ls -alh` (숨김 파일 포함, 자세히, 읽기 쉬운 크기 단위). 별칭은 `config/zsh/zshrc`의 "별칭" 자리에 추가한다.

### oh-my-zsh (2026-12-29)

`scripts/zsh.sh`가 `~/.oh-my-zsh`에 설치한다. 테마는 기본값 `robbyrussell`, 플러그인은 `git`.

- **oh-my-zsh 테마는 프롬프트 모양만 바꾼다.** 배경색·색상표는 터미널(Ghostty의 `theme`, 15번)이 정한다.
- **공식 설치 스크립트를 쓰지 않는다.** `~/.zshrc`를 자기 것으로 바꿔 이 저장소와의 링크가 끊긴다. 수동 설치 방식대로 저장소만 받는다.
- 이 저장소의 히스토리·별칭 설정은 oh-my-zsh를 불러온 **뒤에** 둔다(`ll`은 oh-my-zsh도 정의한다).
- 업데이트: `omz update` (알림만 뜨고 자동으로 하지 않는다)
- 테마 바꾸기: `config/zsh/zshrc`의 `ZSH_THEME`. 이름은 `omz theme list`

### 히스토리

```zsh
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY       # 실행 시각/소요 시간 기록
setopt SHARE_HISTORY          # 여러 터미널 간 실시간 공유
setopt HIST_IGNORE_ALL_DUPS   # 중복은 마지막 것만
setopt HIST_IGNORE_SPACE      # 공백으로 시작하면 기록 안 함 (비밀 다룰 때)
setopt HIST_VERIFY            # !! 확장 시 바로 실행하지 않고 보여줌
```

`HIST_IGNORE_SPACE`가 실용적이다 — 토큰이 들어간 명령은 앞에 공백을 붙여 치면 남지 않는다.

### 검증

```bash
zsh -lic 'for c in git gh brew ghostty; do echo "$c ${_comps[$c]}"; done'
zsh -ic  'compaudit'   # 권한 경고 없어야 함
```

**메모** — `bindkey -v`(vim 키 바인딩)는 주석으로만 넣어뒀다. vim에 익숙해도 줄 편집 동작이
크게 바뀌는 변경이라 기본으로 켜지 않았다. 원하면 주석만 풀면 된다.

---

## 17. Dock 정리 ✅

**실행: [`scripts/dock.sh`](scripts/dock.sh)**

왼쪽부터의 순서:

```
[범용]   Finder · 앱 · App Store · 시스템 설정 · iPhone 미러링 · 메모 · TV · 음악 · Google Chrome
  (빈 칸)
[업무]   비워 둔 자리                     ← 선택(업무용 PC). 안 고르면 이 자리와 빈 칸 하나가 빠진다
  (빈 칸)
[코딩]   Ghostty · Orca · VS Code(선택 앱) · Claude · ChatGPT · Slack · Notion · Figma(선택 앱)
  (빈 칸)
[코딩 외] Fusion · Bambu Studio          ← 선택 앱. 설치 안 했으면 이 그룹과 빈 칸이 통째로 빠진다
```

앱 목록이 스크립트 상단의 배열 하나로 정리돼 있다. 순서 변경·추가는 그 배열만 고치면 된다.
배열 안의 `--`가 그룹 구분이고, 그 자리에 빈 칸 타일을 하나 넣는다.
**순서와 분류는 사용자가 정한다.** 구분 칸을 넣을 때 앱을 다른 그룹으로 옮기지 말 것
(Figma·Slack·Notion도 개발용 앱이다 — 한 번 임의로 "범용"으로 옮겼다가 되돌렸다).

### 선택 옵션 — 업무용 PC 자리, TV·음악 빼기 (2026-12-29)

setup.sh가 처음에 묻고 `~/.config/nounique-settings/dock.conf`에 저장한다(맥마다 다르므로 저장소에 넣지 않는다).

| 값 | 1이면 |
|---|---|
| `DOCK_WORK_PC` | 범용 그룹 오른쪽에 빈 칸을 하나 더 넣는다. 빈 칸 두 개 사이가 회사 앱 자리다 |
| `DOCK_HIDE_TV_MUSIC` | Apple TV·음악 아이콘을 뺀다 |

- 나중에 바꾸려면 파일의 값을 고치고 `bash scripts/dock.sh`를 다시 실행한다.
- 업무용 자리는 처음엔 비어 있어 빈 칸 두 개가 나란히 보인다. 그 사이로 앱을 끌어다 놓는다.
  `dock.sh`를 다시 돌려도 거기 놓은 앱은 유지된다(첫 번째와 두 번째 빈 칸 사이의 앱).
- Slack처럼 원래 코딩 그룹에 있는 앱을 업무용 자리로 옮기면 그 자리에 남고 코딩 그룹에서는 빠진다.
  **업무용 PC(`DOCK_WORK_PC=1`)에서만** 그렇다. 개인용 맥에서는 항상 위 목록 순서대로 놓인다.

### 그룹 사이 빈 칸 — `spacer-tile`

```xml
<dict><key>tile-data</key><dict/><key>tile-type</key><string>spacer-tile</string></dict>
```

- 앱 아이콘 한 칸 너비의 빈 자리다. 더 좁게 하려면 `small-spacer-tile`.
- 그룹 안의 앱이 전부 설치되지 않았으면 빈 칸이 겹치거나 끝에 남는다. 그래서 스크립트는
  "앞에 놓인 앱이 있고, 이번 그룹에 실제로 놓을 앱이 있을 때만" 빈 칸을 넣는다.
- 손으로 빈 칸을 끌어서 Dock 밖으로 빼면 지워진다.

### 함정: Fusion은 실행기 말고 실제 앱을 고정해야 한다

`~/Applications/Autodesk Fusion.app`은 실제 앱을 띄우는 실행기일 뿐이다. 실제 앱은
`~/Library/Application Support/Autodesk/webdeploy/production/<해시>/Autodesk Fusion.app`이다.
실행기를 고정했더니 Fusion을 켤 때 실제 앱 아이콘이 Dock 끝에 **하나 더** 생겼다(서로 다른 앱으로 취급).
→ 스크립트가 실행할 때 가장 최근의 실제 앱 경로를 찾아 고정한다. 해시는 Fusion 업데이트 때 바뀌므로
업데이트 뒤 아이콘이 물음표가 되거나 두 개가 되면 `dock.sh`를 다시 실행한다.
(Fusion은 첫 실행 때 그 해시 경로로 Dock에 스스로 붙는데, `dock.sh`가 목록을 통째로 다시 쓰므로 정리된다.)

### Dock 끝에 가끔 생기는 배지 달린 아이콘 = Handoff

"Google Chrome — iPhone에서"처럼 뜨는 아이콘은 앱이 아니라 Handoff 표시다(iPhone에서 보던 걸 Mac에서 이어 보기).
Dock 설정과 무관하게 나타났다 사라진다. 없애려면 시스템 설정 > 일반 > AirDrop 및 Handoff >
"이 Mac과 iCloud 기기 간 Handoff 허용" 끄기 (현재는 켜 둠).

### Finder는 설정으로 제어할 수 없다

**`persistent-apps`에 들어 있지 않다.** Dock이 항상 맨 왼쪽에 고정으로 그리는 특별 항목이라
제거하거나 순서를 바꿀 수 없다. 휴지통도 마찬가지로 `persistent-others` 소속이라 별개다.

### 아이콘 하나의 구조

```
tile-data.file-data._CFURLString      file:// URL
tile-data.file-data._CFURLStringType  15 (= file URL)
tile-type                             "file-tile"
```

```bash
defaults write com.apple.dock persistent-apps -array          # 비우고
defaults write com.apple.dock persistent-apps -array-add '…'  # 순서대로 채운다
killall Dock
```

### 함정: 경로의 공백은 %20으로 인코딩해야 한다

`Google Chrome.app`, `App Store.app`, `iPhone Mirroring.app`, `Visual Studio Code.app`,
`System Settings.app` — 이 맥에서만 5개가 해당한다.
인코딩하지 않으면 Dock이 **물음표 아이콘**으로 표시한다.

### 크기와 자동 숨김 — 결론은 "크기를 줄이지 말고 숨겨라"

처음엔 독이 화면을 너무 먹어서 크기를 48 → 36으로 줄였는데 **아이콘이 알아보기 힘들었다.**
42도 여전히 작았다. **문제는 아이콘 크기가 아니라 독이 상시 자리를 차지하는 것**이었다.

자동 숨김을 켜면 평소 공간을 전혀 쓰지 않으므로 크기를 줄일 이유가 사라진다.
→ **기본 48로 되돌리고 자동 숨김을 켰다.**

```bash
defaults write com.apple.dock tilesize -int 48              # 기본 48, 범위 16~128
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0.15    # 가장자리 닿고 올라오기까지(초)
defaults write com.apple.dock autohide-time-modifier -float 0.5   # 애니메이션 속도, 작을수록 빠름
```

`autohide-delay` 기본값(약 0.5초)은 굼뜨다. 그렇다고 `0`으로 두면 커서가 아래를 스치기만
해도 튀어나와 거슬린다. 0.15가 타협점이다.

확대 효과는 꺼둔 상태다. 원하면:

```bash
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -int 64
```

### 최근 사용한 응용 프로그램 영역

```bash
defaults write com.apple.dock show-recents -bool false
```

켜져 있으면 구분선 오른쪽에 최근 실행 앱이 자동으로 붙어 고정 목록과 중복돼 보인다.
되돌리려면 `-bool true`.

### 실행 중인 앱은 고정과 무관하게 표시된다

독 오른쪽에 고정하지 않은 앱이 보이는 건 **지금 실행 중이라서**다(아이콘 아래 점).
종료하면 사라진다. 설정으로 없앨 수 있는 게 아니며, `show-recents`와도 다른 것이다.

### 검증

```bash
defaults read com.apple.dock persistent-apps \
  | grep '_CFURLString"' | sed 's/.*file:\/\///;s/\/";//;s/%20/ /g' | nl
```

**메모** — grep 패턴에 `_CFURLString`만 쓰면 `_CFURLStringType`에도 걸려 개수가 두 배로
세어진다. 따옴표까지 포함해 `'_CFURLString"'` 로 쓸 것.

---

## 18. 트랙패드 — 탭하여 클릭 ✅

**실행: [`scripts/trackpad.sh`](scripts/trackpad.sh)**

증상 두 가지:
1. 트랙패드를 살짝 터치해도 클릭이 안 됨
2. 두 손가락을 대도 우클릭이 안 됨

### ★ 둘은 별개 문제가 아니다

설정을 읽어보니:

```
Clicking            = 0    ← 탭하여 클릭 꺼짐
TrackpadRightClick  = 1    ← 두 손가락 보조 클릭은 이미 켜져 있었다
```

**두 번째가 안 된 원인이 첫 번째였다.** `Clicking = 0`이면 두 손가락으로 *눌러야* 우클릭이
되고, 살짝 *대기만* 해서는 반응하지 않는다. 설정 이름만 보면 독립적으로 보이지만
**두 손가락 탭은 탭하여 클릭에 종속된다.** `Clicking = 1` 하나로 둘 다 해결됐다.

### 도메인이 여러 개다

| 도메인 / 키 | 대상 |
|---|---|
| `com.apple.AppleMultitouchTrackpad` | 내장 트랙패드 |
| `com.apple.driver.AppleBluetoothMultitouch.trackpad` | Magic Trackpad (외장) |
| `NSGlobalDomain com.apple.mouse.tapBehavior` | 시스템 전역 |
| 위 키의 `-currentHost` 판본 | 이것도 함께 써야 확실하다 |

### 함정: defaults만으로는 즉시 반영되지 않는다

값을 쓰고 시스템 설정을 열면 **토글은 이미 켜진 상태로 보이는데 실제 동작은 안 한다.**
트랙패드 드라이버가 설정을 다시 읽지 않았기 때문이다.

**해결: 시스템 설정 > 트랙패드에서 `탭하여 클릭하기` 토글을 껐다 켠다.**
GUI 토글은 드라이버에 즉시 통지되므로 그 시점에 반영된다.
(Claude가 `cliclick`으로 대신 처리 가능 — 0번 항목의 권한 필요)

로그아웃 후 재로그인해도 반영되지만 그쪽이 더 번거롭다.

**메모** — 이 "값은 맞는데 드라이버가 안 읽음" 패턴은 트랙패드 외의 입력 장치 설정에서도
나타난다. `defaults` 적용 후 동작하지 않으면 **해당 GUI 토글을 껐다 켜는 것**을 먼저 시도할 것.

**메모**
- `tcpkeepalive 1`, `powernap 1`은 기본으로 켜져 있어 네트워크 연결이 유지된다.
- `ttyskeepawake 1`도 기본값 — 활성 SSH 세션이 있으면 그 자체로 잠자기를 막는다.
- `disksleep`은 SSD라 세션에 영향 없다.

---

## 19. 잠금 화면 / 화면 보호기 ✅

**실행: [`scripts/lock-screen.sh`](scripts/lock-screen.sh)**

| 항목 | 값 | 소관 |
|---|---|---|
| 화면 보호기 시작 | 30분 | `com.apple.screensaver idleTime` |
| 디스플레이 끄기 (배터리) | 30분 | `pmset -b displaysleep` |
| 디스플레이 끄기 (AC) | 60분 | `pmset -c displaysleep` |
| 암호 요구 | 1시간 | `sysadminctl -screenLock` |

세 값이 순서대로 얽혀 있다:
**화면 보호기(30분) → 디스플레이 끄기(30/60분) → 암호 요구(1시간)**
화면이 꺼져도 1시간 동안은 암호 없이 돌아올 수 있다는 뜻이다.

### 함정: 암호 요구 값은 `defaults`에 없다

macOS 13+ 에서 이 값은 `com.apple.screensaver` 도메인에 저장되지 않는다.
`defaults read` 로는 **`(미설정)`** 으로 나오지만 실제로는 설정돼 있다.

```bash
sysadminctl -screenLock status     # → screenLock delay is 3600 seconds
```

설정에는 관리자 인증이 필요해 자동화되지 않는다:

```bash
sysadminctl -screenLock 3600 -password -
```

### 함정: `-currentHost` 없으면 UI에 반영되지 않는다

```bash
defaults -currentHost write com.apple.screensaver idleTime -int 1800
```

`-currentHost` 를 빼면 값은 써지지만 시스템 설정 화면에 나타나지 않는다.

**메모** — 디스플레이 끄기 시간은 `pmset` 소관이라 [`scripts/power-keep-awake.sh`](scripts/power-keep-awake.sh)
에서 설정한다. 잠자기 방지와 같은 명령에 묶여 있어 분리하면 서로 덮어쓴다.
10번 항목의 값(AC 10분 / 배터리 5분)을 여기 맞춰 60분 / 30분으로 갱신했다.

---

## 20. 선택사항 앱 분리 ✅

**[`Brewfile.optional`](Brewfile.optional)** — 기본 설치에 포함되지 않는 앱.

```bash
brew bundle --file=Brewfile                # 기본 (setup.sh 가 실행)
brew bundle --file=Brewfile.optional       # 선택사항, 필요한 기계에서만
```

| 앱 | 비고 |
|---|---|
| ChatGPT | 캐스크 있음. `brew bundle --file=Brewfile.optional` 로 설치 |
| Figma | 캐스크 있음. 기본 설치였다가 선택으로 옮김(2026-12-29) |
| KakaoTalk | **캐스크 없음.** App Store 전용 배포 |

`setup.sh` 는 시작할 때(sudo 입력 전) **선택 앱을 하나씩 물어보고** 고른 것만 설치한다.
App Store 앱(KakaoTalk)은 묻지 않고 "끝난 뒤 직접 설치" 안내만 한다.

**원칙: 선택사항은 사람에게 묻는다.** 기본 설치로 올리거나 조용히 건너뛰지 않는다.
두 번째 맥(2026-11-17)에서는 setup.sh가 묻지 않고 건너뛰어 ChatGPT가 빠졌고,
`dock.sh`는 ChatGPT를 Dock에 넣으려다 "없는 앱"으로 건너뛰었다. 선택 앱이라도 설치했다면
Dock 구성은 `dock.sh`를 다시 돌리면 맞춰진다(없는 앱은 건너뛰므로 목록은 그대로 둔다).

### 함정: KakaoTalk 은 Homebrew 로 설치할 수 없다

```
Error: Cask 'kakaotalk' is unavailable: No Cask with this name exists.
```

App Store 전용이라 `mas` 로 다뤄야 한다 (`mas search KakaoTalk` → id **869223134**).
Brewfile 에는 이렇게 적는다:

```ruby
brew "mas"
mas "KakaoTalk", id: 869223134
```

**단 무인 설치가 되지 않는다.** 실제로 두 번 막혔다:

| 시도 | 결과 |
|---|---|
| `mas install 869223134` | `sudo: a terminal is required to read the password` |
| `osascript ... with administrator privileges` | `Error: Failed to get sudo uid (1)` |
| `SUDO_UID`/`SUDO_USER` 를 넘겨 재시도 | 프로세스가 0% CPU 로 18분간 멈춤 (App Store 인증 대기 추정) |

mas 7.x 는 설치에 root 권한을 요구하는데, root 로 실행하면 원래 사용자 uid 를 찾지 못한다.
환경변수로 우회해도 App Store 로그인·Apple ID 연결 단계에서 막힌다.

**→ App Store 앱에서 직접 설치하는 것이 확실하다.** 자동화에 매달릴 가치가 없다.

**메모** — `storedownloadd` 프로세스가 떠 있는 것은 다운로드 진행의 증거가 아니다.
항상 상주하는 시스템 데몬이라 이걸로 진행 여부를 판단하면 안 된다.

---

## 21. 데스크탑(Spaces) — 앱 고정과 자동 재정렬 ✅

**실행: [`scripts/dock.sh`](scripts/dock.sh)** (`mru-spaces` 포함)

```bash
defaults write com.apple.dock mru-spaces -bool false && killall Dock
```

**"최근 사용 내역에 따라 Spaces 자동 재정렬"을 끈다.** 기본값은 켜짐이라 앱을 전환할 때마다
데스크탑 순서가 섞인다. 데스크탑이 "자꾸 바뀌는" 것처럼 느껴지는 주원인.

### 앱을 특정 데스크탑에 고정하기

독 아이콘 우클릭 → 옵션 → 다음에 지정 → **이 데스크탑** (데스크탑이 2개 이상일 때만 메뉴가 보임)

### ⚠️ 고정은 "순번"이 아니라 "그 데스크탑 자체"에 걸린다

`com.apple.spaces` 의 `app-bindings` 에 `번들ID → 데스크탑 UUID` 로 저장된다.

| 상황 | 결과 |
|---|---|
| 데스크탑을 뒤에 추가 | 유지 |
| 순서가 바뀜 | 그 데스크탑을 따라감 (더는 "2번"이 아닐 수 있음) — **mru-spaces 끄면 대부분 해결** |
| 고정된 데스크탑을 삭제 | 고정이 끊김 |
| 모니터 뽑았다 다시 꽂음 | 대개 유지, macOS가 데스크탑을 재생성하면 끊김 |

UUID 는 기계마다 새로 생성되므로 **이 고정은 스크립트로 다음 맥에 옮길 수 없다.** 손으로 다시 지정할 것.

### 데스크탑 → 모니터 고정

기본 기능으로는 불가. "디스플레이마다 개별 Spaces 사용"(기본 켜짐)이면 macOS 가 모니터별 배치를
**기억하려고 시도**할 뿐, 명시적으로 고정하는 설정은 없다.

"무조건 2번" / "이 작업공간은 외장 모니터" 가 꼭 필요하면 **AeroSpace** (작업공간을 이름으로 관리,
`persistent-workspaces` 로 선언하면 사라지지 않음). 단 타일링 창 관리자라 Rectangle 방식과 겹친다
→ 보류.


---

## 22. VS Code Vim — hjkl 길게 누르면 악센트 창이 뜨는 문제 ✅

**실행: [`scripts/vscode.sh`](scripts/vscode.sh)** · VS Code를 고른 맥에서만 (14번)

증상: VSCodeVim에서 `j`를 꾹 누르면 커서가 계속 내려가지 않고 `ĵ` 같은 후보 선택창이 뜬다.

원인: macOS의 "길게 누르면 악센트 문자 입력" 기능. 키 반복 대신 후보창을 띄운다.

```bash
defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
```

VSCodeVim 공식 문서가 안내하는 방법이다. **VS Code에만** 적용했다 — 전역(`-g`)으로 끄면
다른 앱에서 악센트 입력까지 사라진다.

> **2026-11-17 변경: 전역으로 바꿨다.** VS Code 밖에서도 영문 키를 길게 누르면 악센트 창이 떠서
> 반복 입력이 되도록 모든 앱에서 껐다 ([`scripts/keyboard-repeat.sh`](scripts/keyboard-repeat.sh)).
> ```bash
> defaults write -g ApplePressAndHoldEnabled -bool false
> ```
> 이미 떠 있는 앱은 재시작해야 반영된다. 악센트 문자는 ⌥ 조합(⌥E 후 E → é)으로 넣을 수 있다.

**⚠️ VS Code를 완전히 종료(⌘Q) 후 다시 열어야 적용된다.** 앱 시작 시 읽는 값이라
"Reload Window"로는 반영되지 않는다.

**메모** — Vim 확장을 손으로 설치해서 Brewfile에 빠져 있었다. 같이 추가했다.

### 키 반복 속도

**실행: [`scripts/keyboard-repeat.sh`](scripts/keyboard-repeat.sh)**

악센트 창을 끈 뒤에도 길게 눌렀을 때 커서 이동이 느렸다. 기본 키 반복 속도 때문이다.

```bash
defaults write -g KeyRepeat -int 2          # 반복 간격, UI 최댓값
defaults write -g InitialKeyRepeat -int 15  # 반복 시작 지연, UI 최솟값
```

`defaults`로는 UI 한계보다 더 빠르게(1 / 10) 줄 수 있지만 오타가 늘 만큼 과해서 쓰지 않았다.
**앱 시작 시 읽는 값이라 VS Code를 다시 재시작해야 한다.** 전체 반영은 로그아웃 후 재로그인.

**메모** — 악센트 창 문제(16:27 실행 / 16:33 설정)도 같은 원인이었다. 이미 떠 있는 앱은
새 `defaults` 값을 모른다. 설정 후 "안 고쳐졌다" 싶으면 앱 재시작 여부부터 확인할 것.

---

## 23. 메뉴 막대 시스템 모니터 — Stats ✅

**실행: [`scripts/stats.sh`](scripts/stats.sh)** · 설치는 [`Brewfile`](Brewfile)의 `cask "stats"`

메뉴 막대에 CPU/GPU/메모리 사용량을 실시간으로 띄우는 기능은 macOS에 없다.
예전엔 iStat Menus(유료)를 썼지만, 무료 오픈소스인 **Stats**(`exelban/stats`)로 충분해서 이쪽을 골랐다.

### 기본 설정 (사용자가 직접 맞춘 상태)

| 항목 | 값 |
|---|---|
| 표시 | **CPU · GPU · RAM · 네트워크**만 |
| 모양 | CPU/GPU/RAM = 세로 라벨 + 선 그래프, 네트워크 = 업/다운 속도 |
| 전체 모듈(합치기) | 켬 — 메뉴 막대 아이콘 하나로 묶임 |
| 위치 | Wi-Fi 바로 왼쪽 (아래 "메뉴 막대 순서") |
| 로그인 시 시작 | 켬 |
| 업데이트 확인 | 한 달에 한 번 |

```
… [CPU ⌇][GPU ⌇][RAM ⌇] ↑↓KB/s   Wi-Fi   한   100% 🔋   제어센터  시계
```

첫 실행 마법사에서는 프리셋 "확장" / 자동 시작 / 백그라운드 업데이트를 골랐다가, 이후 사용자가 설정 화면에서
위 상태로 바꿨다. 스크립트는 최종 상태를 `defaults`로 직접 써서 마법사 없이 같은 모습으로 띄운다.

### 그래프 모양 바꾸는 곳

메뉴에 바로 안 보인다. **설정 창 → 왼쪽에서 모듈(CPU 등) → 오른쪽 위 스위치 옆 톱니바퀴(⚙) → `위젯` 탭**.
미리보기를 누르면 켜지고 꺼진다. 여러 개를 같이 켤 수 있고 끌어서 순서를 바꾼다.
(소스: `Kit/module/window.swift`의 `WidgetSelectorView`)

| 모듈 | 고를 수 있는 위젯 |
|---|---|
| CPU | mini, line_chart, bar_chart, pie_chart, tachometer, label, icon |
| GPU | mini, line_chart, bar_chart, tachometer, text, label, icon |
| RAM | mini, line_chart, bar_chart, pie_chart, tachometer, memory, state, text, label, icon |

`defaults` 키:
- `<모듈>_state` — 모듈 켜기/끄기
- `<모듈>_widget` — 켤 위젯 목록(쉼표 구분). 빈 문자열이면 모듈은 켜져 있어도 메뉴 막대에 안 보인다
- `<모듈>_<위젯>_position` — 모듈 안 위젯 순서 (`label`이 0이라 라벨이 앞에 붙는다)
- `CombinedModules` — 전체 모듈 합치기
- `update-interval` — `Silent` / `At start` / `Once per day` / `Once per week` / `Once per month` / `Never`

### 마법사 건너뛰기와 로그인 시 시작

- `setupProcess` 또는 `runAtLoginInitialized`가 있으면 마법사를 띄우지 않는다 (`Stats/helpers.swift`).
- **⚠️ Stats 버그** — 마법사에서 "자동 시작"을 골랐는데 앱을 재시작하자 설정의 "로그인 시 시작" 스위치가 꺼져 있었다.
  `runAtLoginInitialized`는 있고 `LaunchAtLoginNext`가 없으면 시작할 때 `LaunchAtLogin.migrate()`가
  옛 방식(SMLoginItem) 등록 상태(없음)를 새 방식(SMAppService)으로 옮기면서 등록을 지운다 (`Kit/helpers.swift`).
  스크립트는 `LaunchAtLoginNext = 1`을 미리 써서 이걸 막는다.
- 앱 스위치가 쓰는 `SMAppService.mainApp`은 셸에서 대신 켤 수 없다. 그래서 스크립트는 System Events
  로그인 항목으로 등록한다. 이 경우 Stats 설정 화면의 스위치는 꺼진 채로 보여도 로그인 시 실행된다.

### 메뉴 막대 순서

**실행: [`scripts/menubar.sh`](scripts/menubar.sh)** (시스템 항목) + `scripts/stats.sh` (Stats)

기본 배치: 오른쪽 끝(제어 센터·시계 제외)부터 **배터리 → 한/영 → Wi-Fi → Stats**, 그 왼쪽에 나머지 앱.

메뉴 막대 아이콘 위치는 아이콘을 띄우는 앱마다 자기 `defaults`에 **오른쪽 끝에서 잰 거리(pt)**로 저장한다.
값이 작을수록 오른쪽이다. 원하는 배치로 맞춘 이 맥에서 읽은 값:

| 항목 | 도메인 | 키 | 값 |
|---|---|---|---|
| 배터리 | `com.apple.controlcenter` | `NSStatusItem Preferred Position Battery` | 201 |
| 한/영 | `com.apple.TextInputMenuAgent` | `NSStatusItem Preferred Position Item-0` | 277 |
| Wi-Fi | `com.apple.controlcenter` | `NSStatusItem Preferred Position WiFi` | 321 |
| Stats | `eu.exelban.Stats` | `NSStatusItem Preferred Position CombinedModules` | 359 |

다른 앱은 이보다 큰 값을 받아 왼쪽으로 붙는다. 값은 float 형식(`-float`)이다.
⌘를 누른 채 아이콘을 끌면 순서를 바꿀 수 있고, 그러면 이 값도 바뀐다. 순서를 바꿨으면 스크립트 값도 고칠 것:

```bash
for d in com.apple.controlcenter com.apple.TextInputMenuAgent eu.exelban.Stats; do
  defaults read $d | grep "Preferred Position"; done
```

**메모**
- 외부 모니터가 연결된 상태에서는 Stats 창이 외부 모니터에 떴다. `screencapture -x`는 메인 화면만 찍는다.
  `screencapture -D 2`로 찍거나 `displayplacer list`로 배치를 먼저 볼 것. 음수 좌표 화면에서는
  `cliclick` 좌표 클릭이 빗나가서 System Events로 버튼 이름을 눌렀다(`click button "다음" of window 1`).
- 처음에 Claude가 마법사를 혼자 넘기다 지적받았다. **마법사나 옵션 화면에서 고를 게 있으면 단계마다 사용자에게 물어볼 것.**
  여기서 고른 값이 다음 맥의 기본값이 된다.
- 사용자가 켠 "로그인 시 시작" 스위치를 Claude가 확인하지 않고 다시 눌러서 꺼버린 일이 있었다.
  **토글은 누르기 전에 현재 상태부터 볼 것.**

---

## 24. 메뉴 막대 접기 — Hidden Bar ✅

**실행: [`scripts/hiddenbar.sh`](scripts/hiddenbar.sh)** · 설치는 [`Brewfile`](Brewfile)의 `cask "hiddenbar"`

메뉴 막대 아이콘이 많아져서 **Stats 왼쪽을 전부 접었다 폈다** 하게 했다. 사용자가 Hidden Bar를 골랐다.
(같은 종류: Bartender(유료), Ice(무료). macOS 26에서는 셋 다 평이 엇갈린다.)

```
접힘:  ‹  [Tailscale]  [CPU][GPU][RAM] ↑↓   Wi-Fi  한  배터리   제어센터  시계
펼침:  … Claude  ChatGPT  Notion  |  ›  [Tailscale]  [CPU][GPU][RAM] ↑↓   Wi-Fi  한  배터리
```

Hidden Bar가 띄우는 아이콘 두 개:
- 화살표 `hiddenbar_expandcollapse` — 누르면 접기/펴기. 우클릭하면 설정 메뉴
- 구분선 `hiddenbar_separate` — **이 왼쪽에 있는 아이콘이 접힌다.** 접을 때 구분선 길이를 화면보다 길게
  늘려서(이 맥에서 3362pt) 왼쪽 아이콘을 화면 밖으로 밀어낸다

위치는 23번의 "메뉴 막대 순서"와 같은 방식(오른쪽 끝에서 잰 거리)으로 미리 써둔다:

| 항목 | 값 |
|---|---|
| Stats | 359 |
| Tailscale | 362 (32번) |
| 화살표 | 700 — 365였는데 27.3에서 Stats 오른쪽으로 가서 키웠다 (2026-12-30) |
| 구분선 | 707 (macOS 27에서는 쓰지 않는다. 화살표가 경계다) |

옵션 (`com.dwarvesv.minimalbar`):

| 키 | 값 | 비고 |
|---|---|---|
| `isAutoStart` | true | 로그인 시 시작. 이것만으로는 macOS 업데이트 재시동 뒤 안 켜진 적이 있어(2026-12-30) 로그인 항목에도 등록한다 |
| `isShowPreferences` | false | 기본값 true면 실행할 때마다 설정 창이 뜬다 |
| `isAutoHide` / `numberOfSecondForAutoHide` | 앱 기본값 (켬 / 10초) | 펼친 뒤 10초 지나면 다시 접힘 |
| `hoverToExpand` | 앱 기본값 (끔) | 클릭해야 펼침 |
| `newAppDefaultSection` | 2 | 처음 보는 앱은 숨김 (0=물어보기, 1=보임) |
| `pinnedSections` | 앱별 0/1 | 0=보임, 1=숨김. Stats·Tailscale만 0, 나머지 타사 앱은 1 |
| `pinnedDragLocks` | 앱 목록 | 설정의 "드래그 무시". 여기 없으면 화살표 오른쪽 아이콘이 다시 "보임"으로 돌아간다 |

기본값은 소스(`dwarvesf/hidden`의 `AppDelegate.defaultPreferenceValues`)에서 확인했다.

### macOS 27.3부터 달라진 것 (2026-12-30)

증상: 27.3.1 업데이트 뒤 화살표가 `‹`에서 `«`로 바뀌고 Tailscale이 사라졌다. `«`는 Hidden Bar가 아니라 **macOS의 넘침 버튼**이고,
Hidden Bar는 꺼져 있었다. `«`는 자리가 모자랄 때만 나오고 넣을 앱을 고를 수 없어서 Hidden Bar를 대신하지 못한다.

1. **권한이 필요하다.** 시스템 설정 > 개인정보 보호 및 보안 > **시스템 및 앱 보호 기능 오버라이드** > `+` > Hidden Bar >
   "시스템 보호 기능 오버라이드" > 다섯 줄 모두 "확인" > 허용 > Touch ID(사람). 권한 없이 켜면 접히지 않고 Stats까지 사라진다.
   - 27.3에서 손쉬운 사용 권한이 이쪽으로 옮겨졌다. 모든 데이터 접근과 Mac 전체 제어를 허용하는 넓은 권한이므로 **Claude는 사용자가 켜라고 할 때만** 누른다.
   - Ghostty·Rectangle·KeyMap은 업데이트 뒤 이 목록에 그대로 있었다. 
     이 화면에는 스위치가 없어 `grant-permissions.sh`가 Rectangle을 "목록에 없음"으로 잘못 판정했다. 이름 다음 글자가 "전체 Mac 및 모든 앱 제어"이면
     허용된 것으로 보게 고쳤다(2027-01-01, 27.3.1). 목록에 없는 앱을 `+`로 넣는 것은 스크립트가 하지 못한다.
   - **Claude가 누르는 법** (2027-01-01에 이 순서로 됐다): 사용자는 Touch ID만 한다.
     1. `+`는 `cliclick`으로 누른다. 파일 선택 창에서 Hidden Bar를 고른다(목록은 스크롤해서 좌표로).
     2. 선택 창의 **추가** 버튼은 `cliclick`으로 안 눌렸다. 접근성으로 눌러야 한다:
        `tell process "System Settings" to click button "추가" of splitter group 1 of window "열기"`
     3. "시스템 보호 기능 오버라이드" → "확인" 다섯 개(아래 세 개는 스크롤해야 보인다) → 허용. 모두 `cliclick`.
        누르는 시간이 너무 짧으면 무시될 수 있어 `dd:x,y w:150 du:x,y`로 눌렀다.
     4. 다섯 줄에는 모든 데이터 읽기·삭제, 로그인된 사이트(은행 포함) 이용, 입력 내용(암호 포함) 읽기가 들어 있다. **인증 전에 사용자에게 이 내용을 알릴 것.**
   - 화면 열기: `open "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility"`
2. **앱별로 숨긴다.** 자리로 구분하던 방식이 아니다. `scripts/hiddenbar.sh`가 Stats·Tailscale만 보임으로, 나머지는 숨김으로 고정한다.
   새 앱을 깐 뒤 아이콘이 계속 보이면 스크립트를 다시 돌린다.
3. 펼치면 자리가 모자라 화살표와 일부 아이콘이 `«` 안으로 들어갈 수 있다. 10초 뒤 저절로 접힌다. 처음 한 번은 안내 풍선 때문에 안 접힐 수 있다.
4. ⚠️ **27.4 베타에서는 숨기기가 막혔다** ([#646](https://github.com/consolelabs/hidden/issues/646)). 27.4로 올리기 전에 이 이슈를 확인할 것.

**메모**
- 처음 실행하면 접힌 상태로 시작한다. 실행 직후 스크린샷에 화살표가 안 보여도 몇 초 뒤 다시 찍으면 보인다.
- 펼침/접힘 확인은 System Events로 구분선 크기를 읽으면 된다. 접힘이면 수천 pt, 펼침이면 22pt 정도다:
  `tell process "Hidden Bar" to get size of every menu bar item of menu bar 2`
- AX `click`(AXPress)으로는 토글되지 않았다. `cliclick`으로 좌표를 눌러야 했다.

---

## 25. 메뉴 막대 시계 24시간제 ✅

**실행: [`scripts/menubar.sh`](scripts/menubar.sh)**

GUI 경로: 시스템 설정 > 일반 > 날짜 및 시간 > 24시간 형식

```bash
defaults write -g AppleICUForce24HourTime -bool true          # 시스템 전체 시간 형식
defaults write com.apple.menuextra.clock Show24Hour -bool true # 메뉴 막대 시계
killall ControlCenter                                         # 메뉴 막대 시계 다시 읽기
```

`11월 11일 (수) 오전 1:38` → `11월 11일 (수) 01:38`

## 26. 화면보호기 중 VS Code 작업이 멈추는 문제 — App Nap 끄기 ✅

**실행: [`scripts/vscode.sh`](scripts/vscode.sh)**

증상: VS Code에서 에이전트(Codex 등) 작업을 돌려두면 화면보호기가 켜진 동안 멈춘 것처럼 보인다.

화면보호기는 화면만 덮을 뿐 시스템 잠자기와는 별개다. 원인은 App Nap이다. 화면보호기가 창을 모두 가리면 macOS가 VS Code를 아무도 안 보는 앱으로 보고
타이머·네트워크·CPU를 아껴 쓰게 한다. Claude 데스크톱 앱은 스스로 App Nap에서 빠지는 요청을 걸어두지만
(`pmset -g assertions`에 `NoIdleSleepAssertion named: "Electron"`), VS Code는 아무것도 걸지 않는다.

```bash
defaults write com.microsoft.VSCode NSAppSleepDisabled -bool true   # VS Code만 App Nap 제외
```

- VS Code를 완전히 종료(⌘Q)했다 다시 열어야 적용된다.
- 전역(`-g`)으로 끄지 않는다. 모든 앱이 안 자서 배터리를 더 먹는다.
- 한계: Chromium이 안 보이는 창의 화면 처리를 늦추는 건 별개라 이 설정으로는 안 꺼진다. 에이전트 본체는 별도 프로세스라 영향이 적다.
- 멈춘 것처럼 보이는 다른 원인: 명령 실행 승인 대기. 화면이 꺼져 있으면 승인 창을 못 본다.
- 화면이 잠겨도 프로그램은 계속 돈다.

---

## 27. 두 번째 맥 셋업에서 생긴 문제 전체 기록 (2026-11-17)

MacBook Air M1(`NoUnique-MacbookAirM1`)을 밀고 이 저장소로 다시 셋업했다. 막힌 지점을 전부 남긴다.
각 항목의 해결은 해당 스크립트에 반영했다.

### 저장소를 받는 순서 — git 스텁을 건드리지 말 것

CLT가 없는 상태에서 `/usr/bin/git`을 실행하면(`git --version` 포함) **CLT 설치 창이 뜬다.**
`/usr/bin/git`은 진짜 git이 아니라 설치 유도 스텁이다. `setup.sh --check`도 같은 이유로 CLT 설치 전에는 돌리지 않는다.

저장소 위치는 `~/_GIT_REPO/settings`로 고정한다(`~/.zshrc`, Ghostty 설정이 이 경로로 링크된다).

```bash
# 1) git 없이 압축본으로 받는다
mkdir -p ~/_GIT_REPO/settings
curl -fsSL https://codeload.github.com/NoUnique/settings/tar.gz/refs/heads/master \
  | tar -xz -C ~/_GIT_REPO/settings --strip-components=1
~/_GIT_REPO/settings/macOS/setup.sh

# 2) brew git이 생기면 같은 자리에서 git 저장소로 바꾼다 (경로가 안 바뀌어 링크가 유지된다)
cd ~/_GIT_REPO/settings
git init -b master && git remote add origin https://github.com/NoUnique/settings.git
git fetch origin && git reset origin/master && git branch -u origin/master
# 3) SSH 인증이 끝나면
git remote set-url origin git@github.com:NoUnique/settings.git
```

### 권한(0번) — 화면 기록은 목록에 안 뜬다

- 손쉬운 사용은 소문자 `claude`를 켜면 바로 반영됐다.
- 화면 기록은 `screencapture`가 실패만 하고 **요청 창을 띄우지 않아** 목록에 `claude`가 나타나지 않았다.
  `+`로 `claude.app`을 직접 추가하고 Claude 앱을 재시작해야 했다.
- 권한 없이 `setup.sh`를 돌리면 `notifications.sh`가 `-1719`(보조 접근 불허)로 실패하고
  `notifications-clear.sh`도 경고만 내고 지나간다. **setup.sh는 실패해도 멈추지 않으므로**
  권한을 켠 뒤 두 스크립트를 다시 돌렸다.

### Chrome — 외부에서 설치된 앱 위에 cask를 깔면 실패

Safari로 받은 DMG로 Chrome이 이미 설치돼 있었다(`com.apple.quarantine`에 `Safari`).
그 위에서 `brew bundle`이 `sudo chgrp -hR admin "/Applications/Google Chrome.app"`을 하다
`Operation not permitted`로 실패 → cask 미등록, `brew bundle check` 계속 실패.

macOS의 **앱 관리(App Management)** 보호 때문이다. 다른 경로로 설치된 앱 번들은 sudo로도 고칠 수 없다.

**해결**: 외부 설치본을 지우고 brew로 다시 설치. 이렇게 하면 sudo도 묻지 않는다.

```bash
osascript -e 'tell application "Google Chrome" to quit'
rm -rf "/Applications/Google Chrome.app"     # 프로필은 ~/Library에 남는다
brew install --cask google-chrome
```

**교훈**: 셋업 전에 브라우저 등을 수동 설치했다면 Brewfile에 있는 앱인지 확인하고 지운 뒤 진행한다.

**재설치 후 첫 실행 창**: brew로 설치한 앱도 처음 열면
"'Google Chrome'은(는) 인터넷에서 다운로드된 앱입니다. 열겠습니까?"(Gatekeeper)가 뜬다.
cask가 quarantine 속성을 붙이기 때문이다. 서명을 확인하고 **열기**를 누른다.

```bash
spctl -a -vv "/Applications/Google Chrome.app"
# → accepted / source=Notarized Developer ID / origin=Developer ID Application: Google LLC (EQHXZ8M8AV)
```

Brewfile의 다른 앱(Rectangle, Ghostty, Orca, Stats, Hidden Bar, Slack, Notion)도
처음 열 때 같은 창이 뜬다. 셋업 중 스크립트가 앱을 띄우면(`open -a`) 그 자리에서 뜨므로 바로 확인한다.
프로필·로그인 정보는 `~/Library/Application Support/Google/Chrome`에 있어 앱을 지웠다 깔아도 유지됐다.

### 한/영 키 — symbolichotkeys가 반영되지 않음

12번 항목 참고. 값은 다 들어갔는데 우측 ⌘가 아무 일도 안 했다.
`activateSettings -u`로 즉시 반영 → `key-remap.sh`에 추가.

### zshrc — 기계 전용 줄이 다른 맥에서 오류

`. "/Users/nounique/.unity/env"`(Unity 설치기가 넣은 줄)가 Unity 없는 맥에서
`no such file or directory`를 냈다. `[[ -f ~/.unity/env ]] && . ~/.unity/env`로 바꿨다.
**설치 프로그램이 `.zshrc`에 줄을 추가하면 그 줄은 이 저장소 파일에 들어간다**(심볼릭 링크라서).
기계 전용이면 `~/.zshrc.local`로 옮기거나 존재 검사를 붙일 것.

### Rectangle — 타일 충돌 창, 그리고 3상태 값

9번 항목 참고. 드래그 정렬은 macOS(애니메이션), 단축키는 Rectangle.
`windowSnapping`은 `-int 2`(끔)이어야 한다. `-bool false`는 "미설정"이라 Rectangle이
실행할 때마다 macOS 위쪽 가장자리 타일링을 꺼버린다.

### Ghostty / 잠금 화면 — setup.sh 안내에서 빠져 있던 사람 단계

- Ghostty의 Quick Terminal(⌥⌘T)은 손쉬운 사용 권한이 있어야 전역으로 동작한다(15번 ③).
  `setup.sh` 마지막 안내에 Rectangle만 있어서 놓쳤다 → 안내에 추가.
- 잠금 화면 암호 요구는 관리자 인증이 필요해 스크립트가 설정하지 않는다(19번).
  기본값 300초로 남아 있었다 → 안내에 `sysadminctl -screenLock 3600 -password -` 추가.
  설정 직후 `status`가 잠깐 이전 값을 보여주니 몇 초 뒤 다시 확인한다.

### 로컬 네트워크 / 자동화 권한 창

- Stats가 "로컬 네트워크 기기 찾기"를 요청 → **허용 안 함**. 메뉴 막대 모니터에 필요 없다.
  방침: 로컬 네트워크는 기본 거부, NAS 접근처럼 꼭 필요한 것만 허용.
- **macOS 업데이트(26.5.1 → 26.7.3) 후 재부팅하자 같은 창이 다시 떴다.** 앞에서 거부했어도 OS 업데이트 뒤에
  다시 묻는다. 같은 결정(허용 안 함)으로 처리.
- 같은 재부팅에서 로그인 항목으로 뜬 Ghostty가 "인터넷에서 다운로드된 앱" 첫 실행 창을 띄웠다
  (앞서 `open`으로 실행했어도 확인 창을 실제로 누른 적이 없으면 다시 뜬다). `spctl -a -vv`로 공증 확인 후 열기.
- **교훈: 재부팅·OS 업데이트·로그인 직후에도 화면을 먼저 캡처한다.** 사람이 "업데이트했어"라고 하면
  다른 작업 전에 화면부터 본다. 이번엔 이걸 안 해서 사람이 먼저 지적했다.
- Rectangle 동작 확인용으로 `tell application "Finder"`를 쓰자 "claude가 Finder를 제어하려 함" 창이 떴다.
  검증 목적이라면 앱 자동화 권한이 필요 없는 방법(System Events로 창 위치 읽기 등)을 쓴다.

### SSH 키 — NAS 백업에서 복원

이전에 밀기 전 백업: `smb://NoUnique-NAS/backup/NoUnique-MacBookAirM1/2026-11-17_012204`
(`백업_복원안내.txt` 참고). `.ssh`는 `Archives/05_dotfiles.tar.gz`에 있다.

```bash
open smb://NoUnique-NAS.local                          # 로그인은 사람이
A=/Volumes/backup/NoUnique-MacBookAirM1/<날짜>/Archives/05_dotfiles.tar.gz
shasum -a 256 "$A"                                     # _logs/05_dotfiles.result.json 의 archive_sha256 과 대조
R=$(mktemp -d); tar -xzf "$A" -C "$R" --include='*/.ssh/*'
# agent/ (소켓) 제외하고 복사 → chmod 700 ~/.ssh, 개인키·config 600, .pub 644
```

- `~/.ssh/config`는 덮어쓰지 말고 합친다: 이 저장소의 github.com 블록(`UseKeychain`)
  + 백업의 서버 호스트(`nounique-server`, `nounique-workstation1`) + colima `Include`.
- **복원한 키가 GitHub에 등록돼 있지 않았다.** 계정에는 6번에서 만든 다른 키만 있었다.
  `ssh -v`로 키를 제시했는데 거부되는 걸 확인하고, `https://github.com/NoUnique.keys`로 대조했다.
  `gh auth login`에서 기존 `~/.ssh/id_ed25519.pub`를 업로드(제목 `NoUnique-MacbookAirM1`)해 해결.
- 이 키는 passphrase가 없다.

### 선택 앱(ChatGPT)이 묻지도 않고 빠짐

`setup.sh`가 `Brewfile.optional`을 건너뛰어 ChatGPT가 설치되지 않았고 Dock에서도 빠졌다.
Claude는 이걸 "기본 설치로 올릴까"로 물었는데, **선택사항은 기본으로 올리지 않고 기계마다 사람에게 묻는 게 맞다.**
→ `setup.sh`가 시작할 때 선택 앱을 하나씩 묻도록 수정(20번). 이 맥에서는 설치했다.

```bash
brew install --cask chatgpt     # OpenAI OpCo, LLC 서명·공증 확인
bash scripts/dock.sh            # Dock에 ChatGPT 반영
```

### 권한을 켠 뒤에는 확인부터 — 묻기 전에 화면을 본다

사람이 Ghostty 손쉬운 사용 권한을 이미 켰는데 Claude가 확인 없이 "켜달라"고 다시 물었다.
**권한 상태는 시스템 설정 손쉬운 사용 화면을 캡처해 직접 확인한다.** 켜져 있으면 앱만 재시작한다.

```bash
# 창이 없을 때만 재시작 (Ghostty는 숨김 실행이라 보통 창이 없다)
osascript -e 'tell application "System Events" to count windows of process "ghostty"'   # → 0
killall ghostty && open -g -j -a Ghostty
```

확인: Finder를 앞에 둔 채 ⌥⌘T → `ghostty` 창 수가 0 → 2로 늘면 전역 단축키가 동작한 것.

### 미해결

- `brew doctor`: Command Line Tools 새 버전 경고 → **이 macOS에선 해결 불가, 무시한다.**
  - 설치된 CLT는 26.6(macOS 26.5.1용 최신). brew가 요구하는 건 "Xcode 27용 CLT"인데 macOS 27 전용이라
    `softwareupdate`에 뜨지 않는다. 숨은 목록을 보려면
    `touch /tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress; softwareupdate -l` → 26.5/26.6만 나온다.
  - 경고를 없애려면 macOS 27로 메이저 업그레이드해야 한다. 그건 사람이 정할 일이라 셋업에서 하지 않는다.
  - 26.7.3으로 마이너 업데이트한 뒤에도 같다: 제공되는 CLT는 여전히 26.5/26.6뿐, 경고 유지
    (`brew doctor`는 이 조합을 "Tier 2 configuration"이라고도 표시). macOS 27.2.1로 올려야 사라진다.

#### setup.sh 순서 재구성 — 안내와 선택을 전부 맨 앞으로 (2026-11-17)
- 문제: 선택 앱 질문이 TCC 안내 뒤에 있었고, 사람이 할 일(잠금화면 비밀번호, SSH, 앱별 권한)은
  끝에 가서야 알 수 있었다. 사용자는 **시작하기 전에 할 일 전부와 고를 것 전부를 알고, 선택은 처음에 끝내길** 원한다.
- 조치: setup.sh 맨 앞에 `[0] 전체 안내`(시작 전 / 자동 구간 중 뜰 수 있는 창 / 끝난 뒤)를 출력하고,
  이어서 선택 앱 y/N과 SSH 키 출처를 한 번에 받은 뒤 요약을 보여주고 `이대로 진행? [Y/n]`.
  `sysadminctl`은 sudo 바로 다음으로 옮겼다. 끝의 안내는 고른 SSH 방식에 맞춰 출력한다.
- 함정: macOS 기본 bash 3.2에서는 `$( case ... ) ... esac )`처럼 명령 치환 안에 `case`를 쓰면
  `)` 때문에 구문 오류가 난다 → 변수에 먼저 담는다.

#### 3D 프린팅 앱 — Fusion(무료 개인용), Bambu Studio (2026-11-17, 이 맥에만)
- 둘 다 `Brewfile.optional`에 넣었다 → 다른 맥에서는 setup.sh 시작 때 y/N으로 묻는다(기본 설치 아님).
- `autodesk-fusion` 캐스크는 앱이 아니라 Client Downloader(`--quiet`)를 실행해 `~/Applications/Autodesk Fusion.app`에
  설치한다(/Applications 아님, 수 GB 다운로드라 오래 걸린다 → 백그라운드로 돌린다).
- 무료 개인용은 별도 설치본이 없다. 같은 앱에서 로그인 후 라이선스를 "개인용"으로 고르는 것이다(사람 단계).
- `bambu-studio`는 `/Applications/BambuStudio.app`. 로컬 네트워크 요청은 **허용**(프린터 LAN 연결에 필요).
- **프린터: Bambu Lab P2S** (사용자가 처음에 알려 준 모델. 다시 묻지 말 것).
- Bambu Studio 첫 실행 (2026-11-17) — 순서와 처리:
  1. Gatekeeper "인터넷에서 다운로드된 앱" → 열기.
  2. 마법사: 지역 "아시아 태평양" → 사용자 경험 개선 프로그램(사용 데이터 공유) **건너뛰기** →
     프린터 선택은 기본이 **전부 체크**라 "모두 지우기" 후 **P2S만** → 필라멘트 기본값 →
     Bambu Network 플러그인 설치 체크 유지(로그인·출력 전송에 필요) → 완료.
  3. 완료 직후 로컬 네트워크 요청 → 허용. 프리셋 패키지 업데이트(BBL 2.9.0.81) → 확인.
  4. 함정: "Bambu 네트워크 플러그인 다운로드 — 성공적으로 설치했습니다" 창이 **메인 창 뒤에 숨어** 떠 있어서
     로그인/등록 클릭이 먹지 않았다. `System Events`로 창 목록을 보고 AXRaise → 확인.
  5. 로그인/등록 → "가입하기" 탭: 생년월일·이메일·인증 코드(코드 보내기)·비밀번호 = 사람 단계.
  6. 사용자가 가입·로그인·P2S 연결까지 완료 → 장치 탭 카메라 라이브뷰 동작 확인 (2026-11-17).
- **Fusion 설치 실패 기록 (2026-11-17)**
  1. `brew install --cask autodesk-fusion` → brew는 "successfully installed"인데 실제로는 깨졌다.
     설치 프로그램(streamer)이 `claude`의 자식으로 돌면서 압축 해제를 재시도할 때 앱 번들을 고치려 했고,
     macOS **앱 관리** 보호가 막았다 ("Mac에서 'claude'이(가) 앱을 수정하려는 시도를 차단했습니다").
     로그: `~/Library/Logs/autodesk.webdeploy.streamer.log`에 `Operation not permitted`.
     결과: `spctl`이 "a sealed resource is missing or invalid".
  2. 공식 설치 프로그램을 `open`으로 다시 실행 → "최신 버전이 이미 설치되어 있습니다"만 띄우고 고치지 않는다.
  3. `claude`로는 깨진 파일을 지울 수도 없다(같은 보호). → `~/Applications/Remove Autodesk Fusion.app`을 `open`으로
     실행해 제거(확인 창 "Uninstall" 클릭 필요, 'streamer' 다운로드 폴더 접근 요청은 거부해도 됨).
  4. 재설치도 `Install Autodesk Fusion` 자신이 같은 이유로 막힘("권한 문제 — Fusion 파일을 컴퓨터에 쓸 수 없습니다").
  5. **해결: 사람이 앱 관리에서 `Install Autodesk Fusion`을 켬 → 설치 프로그램 `open` 재실행 → 84초 만에 완료.**
     이때는 `claude`에 앱 관리 권한을 주지 않았다(다른 앱을 고치거나 지울 수 있는 권한이라 설치 프로그램에만 줬다).
     **2026-11-20 방침 변경:** 사용자가 앱 관리에서 `claude`·`Claude`를 직접 켰고 켜 둔 채 쓰기로 했다
     (Claude 앱을 재시작해야 적용). System Events는 꺼 둔 상태 — 한/영(NoUnique-KeyMap)에는 필요 없다.
- 정상 설치 후에도 `codesign --verify`는 실패한다. 남는 것은 (a) 실행 중 Fusion이 번들 안에 만드는
  셰이더 캐시 `EffectBlobs/*.ogso` "file added", (b) 배포에서 빠진 내부 테스트/템플릿 플러그인
  (`CAMAPITests10`, `SimTemplate10`) "file missing"뿐. 서명 검사로 판정하지 말고 **앱이 로그인 화면까지 뜨는지**로 판정한다.
- 처리한 창: 설치 프로그램 로컬 네트워크 → 거부, `ADPClientService`(Autodesk 사용 데이터 서비스) 로컬 네트워크 → 거부.
- 교훈(Claude): 백그라운드로 설치를 돌리고 "끝"을 brew 출력으로만 판단하지 말 것. 알림까지 포함해 화면을 보고,
  설치 결과(서명·로그)를 확인한 뒤에야 성공이라고 말한다. 제거 프로그램 확인 창을 화면 확인 없이 5분 기다린 실수도 있었다.
- **로그인 후 "데이터를 로드할 수 없음" (2026-11-17)**: 제목 표시줄은 이미 "개인(상업적 용도로 사용할 수 없음)"인데
  데이터 패널이 "서버에 연결되어 있지 않은 것 같습니다"를 띄우고 다시 시도해도 그대로였다. 인터넷 문제가 아니었다.
  - 원인(Fusion 로그 `~/Library/Application Support/Autodesk/Autodesk Fusion 360/<id>/logs/AppLogFile*.log`):
    새 계정이라 허브(팀)가 없음 → `checkHubStatus: hasAPersonalSite=0, hasTeamHub=0` → 팀 선택(TeamPicker) 화면에서
    허브가 만들어졌지만 실행 중인 Fusion은 "허브 없음" 상태를 계속 들고 있었다.
  - 라이선스 확인도 같은 로그에서: `EntitlementType: Personal/Hobbyist`, `isTrial=false` → 체험판 아님.
  - **해결: Fusion 재시작.** 재시작하자 정상 작업 화면 + 개인용 제한 안내(편집 가능 문서 10개, 읽기 전용 무제한).
  - Fusion은 Cmd+Q(System Events keystroke)를 무시했다. `kill -TERM`으로 끄면 "Fusion 오류 보고서" 창이 뜬다 →
    보고서는 이메일이 들어가므로 보내지 않고 "닫기". 다음엔 사람에게 Fusion 메뉴 > 종료를 부탁하는 편이 깔끔하다.


---

## 28. F1~F12를 표준 기능 키로 ✅

**실행: [`scripts/function-keys.sh`](scripts/function-keys.sh)**

GUI 경로: 시스템 설정 > 키보드 > 키보드 단축키… > 기능 키 > "F1, F2 등의 키를 표준 기능 키로 사용"

증상: fn을 누르지 않아도 F키가 화면 밝기·볼륨 같은 특수 기능으로 동작한다(macOS 기본값).
원하는 동작: fn 없이 누르면 F1~F12, fn과 함께 누르면 특수 기능.

```bash
defaults write -g com.apple.keyboard.fnState -bool true
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u  # 로그아웃 없이 즉시 적용
```

- 적용 뒤 시스템 설정 화면에서 스위치가 켜진 것을 확인했다(macOS 26).
- `setup.sh`가 `scripts/*.sh`를 전부 실행하므로 다음 맥에서는 자동으로 적용된다.

---

## 29. 멀티 에이전트 개발 환경 — fleet (herdr + OpenCode + Claude Code) ✅ 선택 설치

**실행: [`fleet/install.sh`](fleet/install.sh)** · 운영 가이드: [`fleet/config/fleet/README.md`](fleet/config/fleet/README.md)

프로젝트 폴더에서 `fleet` 한 번이면 herdr 위에 팀이 뜬다.
- **Supervisor**: OpenCode, 로컬 vLLM 모델. 계획을 세우고 일을 나눈다.
- **Advisor**: Claude Code. 설계 자문과 리뷰를 맡는다.
- **Worker**: OpenCode 6개, 3×2 격자로 놓인다.

Ghostty를 꺼도 팀은 herdr 서버에서 계속 돈다. setup.sh가 자동으로 설치하지 않으니 필요한 맥에서만 직접 실행한다.

| 구성 | 파일 |
|---|---|
| CLI | `fleet/bin/fleet` → `~/.local/bin/fleet` (Python 3 표준 라이브러리만) |
| 중앙 설정·역할 지침 | `fleet/config/fleet/` → `~/.config/fleet/` |
| OpenCode | `fleet/config/opencode/` → provider·정책·권한(`opencode.jsonc`), 에이전트 정의, skill, 화면 설정(병합) |
| herdr | `fleet/config/herdr/config.toml` (외부 확인 끔, 자체 복원 끔, 알림, 에이전트 바로가기 키) |

**함정**
- **OpenCode 2.x 설정 형식**: v1 문서(opencode.ai/docs)와 형식이 다르다. `providers`·`package`·`settings.baseURL`·`policies` 같은 v2 형식을 쓴다.
- **끊긴 작업 이어받기**: OpenCode v2는 끊긴 작업을 같은 DB를 여는 서버에서 이어 실행한다. 그래서 fleet 에이전트는 전용 DB(`OPENCODE_DB`)를 쓴다. 기본 DB를 쓰면 평소 `opencode`를 켤 때 꺼 둔 팀이 다시 살아난다.
- **herdr 자체 복원은 끈다**: herdr의 에이전트 자동 복원은 고정 인자로만 재시작해서 모델과 지침이 빠진다. 복원은 `fleet resume`이 맡는다.
- **모델이 바뀌지 않음**: OpenCode TUI에는 `--model` 옵션이 없다. 그래서 모델은 `OPENCODE_CONFIG_CONTENT` 환경변수와 `--standalone`으로 넘긴다.
- **모델 서버가 안 보이는 맥**: 설정의 `AL03240578.local`은 같은 네트워크에서만 찾아진다. MacBook Air에서는 `fleet doctor`의 endpoint 두 줄이 HTTP 000이었다(2027-01-01).
  그 서버는 Tailscale에 `al03240578`로 등록돼 있지만 그때 꺼져 있어, Tailscale로 연결되는지는 확인하지 못했다.
- **설치하면 `~/.claude/settings.json`에 훅이 생긴다**: herdr 연동(SessionStart)이라 fleet 밖의 Claude Code 세션에도 적용된다.
- **Claude 지침 전달**: 여러 줄 지침을 herdr 인자로 넘기면 거부된다. 그래서 `--append-system-prompt-file`로 넘긴다.

---

## 30. 다크 모드 ✅ (2026-12-29)

**실행: [`scripts/dark-mode.sh`](scripts/dark-mode.sh)** · GUI: 시스템 설정 > 화면 모드 > 다크

기본값으로 다크 모드를 쓴다. 묻지 않고 적용한다.
`defaults`로 `AppleInterfaceStyle`만 바꾸면 다음 로그인까지 반영되지 않아 System Events로 바꾼다(바로 반영).
"자동"이 켜져 있으면 낮에 라이트로 돌아가므로 같이 끈다.

### 함정: Slack은 맥 설정을 따라오지 않는다

Slack은 앱 안에 자체 테마 설정이 있다. 기본값이 "시스템 따르기" 꺼짐 + 라이트라서 맥을 다크로 바꿔도 밝은 채로 남는다.
로그인한 뒤 앱 안에서 고르는 값이라 `dark-mode.sh`로는 바꿀 수 없다.

1. (사람) Slack 로그인 → `⌘,` → 모양(Appearance) → 색상 모드 **시스템**
2. 그래도 밝으면 `⌘Q`로 완전히 종료했다가 다시 연다. 이 맥에서는 "시스템 따르기"가 켜져 있는데도
   실행 중인 Slack은 밝은 채였고, 다시 띄우자 다크로 바뀌었다.

확인 (`userTheme`이 `dark`면 정상. `slackDefaults`의 `light`/`false`는 Slack 기본값이라 무시한다):

```bash
grep -oE '"(userTheme|systemThemeSyncEnabled)":[^,}]*' ~/Library/Application\ Support/Slack/storage/root-state.json
```

---

## 31. AI 코딩 에이전트 CLI — Claude Code, Codex ✅ (2026-12-29)

```bash
brew install --cask claude-code codex     # setup.sh는 Brewfile로 설치한다
```

| 명령 | cask | 배포 |
|---|---|---|
| `claude` | `claude-code` | Anthropic 공식 (downloads.claude.ai) |
| `codex` | `codex` | OpenAI 공식 (github.com/openai/codex 릴리스) |

- **로그인은 사람이 한다.** 터미널에서 `claude`, `codex`를 한 번씩 실행하고 브라우저로 인증한다. 토큰을 이 저장소나 `~/.zshrc`에 적지 않는다.
- 스스로 업데이트하지 않는다: `brew upgrade --cask claude-code codex`
- Claude 데스크탑 앱에 들어 있는 `claude`와는 별개의 설치다. 설정 폴더 `~/.claude`는 같이 쓴다.
- `codex`는 zsh 자동완성도 설치한다. 바로 안 되면 `rm -f ~/.zcompdump* && exec zsh` (16번).
- VS Code 확장(14번)과는 별개의 설치다. VS Code는 선택 앱이고, 이 CLI들은 기본으로 설치한다.

---

## 32. Tailscale — 메뉴 막대에 항상 보이고 Dock에는 없음 ✅ (2026-12-29)

**실행: [`scripts/tailscale.sh`](scripts/tailscale.sh)** (자리·Dock·자동 시작) + [`grant-permissions.sh`](grant-permissions.sh) (허용) · 설치는 [`Brewfile`](Brewfile)의 `cask "tailscale-app"`

| 키 (`io.tailscale.ipn.macsys`) | 값 | 비고 |
|---|---|---|
| `NSStatusItem Preferred Position Item-0` | 362 | Stats(359)와 Hidden Bar 화살표(700) 사이. 접어도 보이는 것은 24번의 앱별 고정 덕분이다 |
| `HideDockIcon` | true | **창이 모두 닫혔을 때만** 숨긴다. 로그인 안내 창이 떠 있으면 Dock에 보이는 게 정상 |
| `TailscaleStartOnLogin` | true | 로그인 시 시작. 앱이 스스로 등록한다 |

키 출처: https://tailscale.com/kb/1315/mdm-keys

첫 실행 때 뜨는 창:
1. "'Tailscale'에서 VPN 구성을 추가하려고 합니다" → 허용 (스크립트)
2. "새로운 네트워크 확장 프로그램" → 시스템 설정의 스위치 (스크립트) → **Touch ID/암호 (사람)**
3. "Welcome to Tailscale" 안내 창 → **Claude가 로그인 화면까지 넘긴다** (사용자에게 넘기라고 하지 말 것):
   Get started → 권한 둘 다 Granted 확인, Next → 자동 시작 켬·알림 끔(기본값), Next → Sign in to your network
4. 브라우저 로그인 (사람. 약관 동의가 포함된다) → 다른 기기와 **같은 계정**(GitHub)으로. 다른 계정이면 별개의 네트워크가 된다
5. "You are connected" → Next → **Menu bar only** 선택 → Reveal the Tailscale menu (Claude)

5번의 Menu bar only는 `HideDockIcon`과 같은 설정이다(골라도 저장값이 바뀌지 않았다). 한 번 마치면 다시 실행해도 창이 뜨지 않고 Dock에도 없다.
로그인하기 전까지는 메뉴 막대 아이콘에 빨간 느낌표가 붙는다.

**⚠️ 회사 맥이면** 개인 VPN을 써도 되는지 먼저 확인한다. 시스템 설정으로 막혀 있지 않아도 규정은 따로다.

### 완전히 지우기

`brew uninstall`만으로는 **VPN 구성이 남는다.** 순서대로:

```bash
tailscale configure sysext deactivate
brew uninstall --zap --cask tailscale-app
```

그다음 시스템 설정 > VPN > Tailscale ⓘ > **구성 삭제…** (Touch ID). 확인: `scutil --nc list`, `systemextensionsctl list`

- 삭제 중에 "Claude.app이 System Events.app을 제어하려고 합니다"가 뜰 수 있다. Homebrew가 로그인 항목에서 앱을 빼려는 것이다.
  **허용 안 함**을 눌러도 경고만 남기고 삭제는 계속된다.
- `tailscale configure --help`는 앱이 떠 있을 때 응답 없이 멈췄다.

**메모**
- 설치(pkg)가 끝나면 앱이 바로 실행돼 창을 띄운다. 처음에 이 창들을 미리 알리지 않아 사용자가 직접 눌러 버렸고, 지우고 다시 했다.
  **설치 전에 어떤 창이 뜨고 누가 누르는지부터 알릴 것.**
- 네트워크 확장 스위치 바로 아래에 회사 보안 프로그램 스위치가 있었다. 스크립트는 Tailscale 줄만 누르고, 확실하지 않으면 누르지 않는다.
- 네트워크 확장 스위치를 MacBook Air(27.3.1)에서 실제로 켜 봤다 (2027-01-01). 문제 두 개를 `grant-permissions.sh`에서 고쳤다.
  - 이름이 "Tailscale.app"이 아니라 **"Tailscale"**로 나와 못 찾았다 → 둘 다 받는다.
  - 접근성 "누르기"(AXPress)가 오류도 없이 **아무 일도 안 했다** → 위치를 읽어 `cliclick`으로 누른다.
  - 같은 좌표를 손으로 누른 것은 됐다. 고친 스크립트가 꺼진 스위치를 처음부터 켜는 것은 아직 시험하지 못했다.
- 켠 뒤 시트의 "완료"가 눌리지 않았다. 설정은 이미 저장돼 있어 시스템 설정을 종료하고 다시 열면 된다.
- 안내 창을 띄워 둔 채 확장을 켜면 "System Extension Approval Required"가 그대로 남는다. Tailscale을 종료했다 다시 띄우면 Granted로 바뀐다.
- **스위치를 사용자에게 누르라고 하지 말 것.** Claude가 누르고, 사용자는 Touch ID/암호와 로그인만 한다.
