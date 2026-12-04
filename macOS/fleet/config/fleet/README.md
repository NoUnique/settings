# fleet 운영 가이드

Ghostty에서 프로젝트 폴더로 가서 `fleet` 한 번이면 된다. 그러면 herdr 위에 아래 팀이 뜨고, 사용자는 각 에이전트 pane을 직접 보거나 대화에 끼어들 수 있다.

- **Supervisor** 1개: 계획을 세우고 일을 나누고 결과를 검토한다.
- **Advisor** 1개(끌 수 있음): 설계 자문과 리뷰를 맡는다. 파일은 고치지 않는다.
- **Worker** N개: 구현·테스트·리뷰를 한다. 모델이 서로 다른 여러 묶음으로 둘 수 있다.

구성원마다 **하네스**(에이전트 프로그램: `claude` = Claude Code, `opencode` = OpenCode)와 **모델**을 설정으로 정한다. 전부 Claude Code로, 전부 로컬 모델(OpenCode)로, 또는 섞어서 돌릴 수 있다.

settings 저장소 `macOS/fleet/`에 있다. 설치는 `bash macOS/fleet/install.sh`로 한다(macOS, Linux). setup.sh가 자동으로 돌리지 않는 선택 설치다. 설정 파일은 저장소를 가리키는 심볼릭 링크로 연결된다. 설정에 나오지 않는 하네스는 설치하지 않는다.

## 1. 구성

```
Ghostty ─ herdr client ─┐  (Ghostty를 꺼도 아래는 계속 돈다)
                        └─ herdr server (상주)
                              └─ workspace "fleet:<프로젝트>"  ← 팀 하나 = workspace 하나
                                   ├─ tab: supervisor | advisor
                                   │    [SUPERVISOR] <하네스> / <모델>
                                   │    [ADVISOR]    claude --session-id/--resume <uuid>
                                   └─ tab: workers (3x2 격자: 윗줄 01 02 03, 아랫줄 04 05 06)
                                        [WORKER-01..N] <하네스> / <역할> / <모델>
                                          opencode --standalone -s ses_…   또는   claude --session-id <uuid> --model …
fleet CLI (~/.local/bin/fleet) — 상주 프로세스 없음, 명령 실행 때만 동작
  상태: <상태 폴더>/fleet.db (SQLite WAL: 팀·구성원(하네스·모델)·작업·메시지·이벤트)
```

- **통신 경로**: 에이전트끼리는 셸 도구로 `fleet send/ask/task`를 쓴다. fleet은 받는 쪽이 idle이고 입력창이 비었을 때만 `herdr agent prompt`로 대화에 넣는다. 아니면 큐에 넣는다. 그러면 짧게 사는 배달 도우미 프로세스가 `herdr agent wait`로 idle을 기다렸다가 넣고 끝난다.
  - 가능한 경로: Supervisor↔Worker, Worker↔Worker, Supervisor↔Advisor
- **세션 ID를 fleet이 미리 정한다**: OpenCode는 `ses_…`, Claude Code는 UUID다. 그래서 재시작하든 복원하든 같은 대화로 돌아간다.
- **하네스별 차이는 fleet 안의 표 한 곳에 모여 있다**(`HARNESS`): 실행 파일, 세션 ID, 시작·이어가기 인자, 환경변수, 모델 검사, 입력창 인식, 대화 삭제, 창 제목.
- **모델**: 하드코딩하지 않는다. OpenCode는 실행할 때 `OPENCODE_CONFIG_CONTENT`로, Claude Code는 `--model`로 넣는다. OpenCode 에이전트 정의 파일 `fleet-supervisor`와 `fleet-worker`에는 모델이 없다.
- **팀 구성표**: 각 구성원 지침 맨 앞에 팀 구성표(이름, 역할, 하네스, 모델)가 들어간다. Supervisor는 이걸 보고 어느 Worker에게 어떤 일을 줄지 정한다. Claude Code 구성원에게는 fleet 명령 레퍼런스(`skills/fleet/SKILL.md`)도 지침에 붙여 넣는다(OpenCode는 skill로 스스로 불러온다).

## 2. 처음 실행

```bash
cd /path/to/project
fleet            # 팀이 없으면 새로 만들고 herdr 화면에 붙는다
```

- **Claude Code 구성원 첫 실행**: 프로젝트 폴더마다 처음 뜨는 Claude Code pane에 "폴더 신뢰" 확인 창이 한 번 뜬다. 직접 고른다. 확인하기 전에는 그 구성원이 메시지를 받지 못한다.
- **herdr 기본 키**: 접두키는 `Ctrl+B`다. 화면만 떼는 detach는 `Ctrl+B` 다음 `q`다.

## 3. 명령

| 명령 | 동작 |
|---|---|
| `fleet` | 실행 중인 팀이 있으면 재접속한다. 저장된 팀이 있으면 [r]esume/[n]ew를 묻는다. 없으면 새로 시작한다 |
| `fleet start [옵션]` | 새 팀을 시작한다. 옵션은 그 팀에만 적용되는 네 번째 설정 층이다(아래 표) |
| `fleet status` / `fleet list` | 현재 팀 상태(구성원별 하네스·모델) / 모든 프로젝트의 팀 |
| `fleet attach` / `fleet detach` | 화면을 붙인다 / herdr 클라이언트만 종료한다(에이전트는 계속 돈다) |
| `fleet stop` | 이 팀의 workspace를 닫는다. 팀이 남긴 프로세스는 환경변수 표식으로 찾아 정리한다. 대화와 상태는 보존한다 |
| `fleet resume` | 저장된 팀을 구성원별로 저장된 하네스·모델·세션으로 되살린다. 사용자가 끈 Worker는 제외한다 |
| `fleet reset <agent> [--yes]` | 그 에이전트가 쓴 모든 대화 기록을 지우고 같은 pane에서 새 대화로 다시 시작한다(완전히 잊게 하기). 예: `fleet reset advisor`. 되돌릴 수 없다 |
| `fleet delete [--yes]` | 팀을 끄고 fleet 기록, 팀 폴더, 구성원들의 대화 기록을 모두 지운다. 되돌릴 수 없다 |
| `fleet scale N` | 실행 중인 Worker 수를 N으로 맞춘다. 늘릴 때는 설정의 묶음 대비 모자란 묶음부터 채운다. 줄일 때는 유휴 Worker부터 끄고, 바쁜 Worker는 현재 턴이 끝난 뒤 끈다 |
| `fleet worker list` | Worker별 ID·상태·herdr 상태·역할·하네스·모델·담당 작업을 보여준다 |
| `fleet worker add [N] [--harness H] [--model M] [--role R]` | 새 세션과 새 pane으로 Worker를 추가한다. 하네스·모델을 생략하면 설정의 묶음 대비 모자란 묶음부터, 다 차 있으면 첫 번째 묶음으로 만든다 |
| `fleet worker stop ID` | 정상 종료한다. 바쁘면 현재 턴이 끝난 뒤 끈다 |
| `fleet worker kill ID` | 즉시 종료하고 관련 프로세스를 정리한다 |
| `fleet worker restart ID` | 프로세스를 다시 띄우고 같은 세션으로 이어간다 |
| `fleet worker resume ID` | 꺼진 Worker를 기존 세션으로 복원한다 |
| `fleet worker focus ID` | 그 Worker의 pane으로 이동한다 |
| `fleet config show [--json]` | 병합된 최종 설정과 값마다 어느 층에서 왔는지 보여준다 |
| `fleet config set [--project] <키.경로> <값>` | 한 값만 바꾼다. 공용 파일, `--project`면 프로젝트 파일. 바꾼 뒤 구성 전체를 검사하고 틀리면 되돌린다 |
| `fleet config [edit] [--project]` | 설정 파일을 편집기로 연다 |
| `fleet logs [-n N] [-f]` | 팀 이벤트를 본다. 오류 로그는 `<상태 폴더>/fleet.log` |
| `fleet doctor` | 설정, 설치, 연동, 엔드포인트, 남은 프로세스를 진단한다. 설정에 나오는 하네스만 검사한다 |
| `fleet send/ask/task/inbox/whoami` | 에이전트용 통신 명령. 사용자가 써도 된다(보낸 사람이 `user`로 표시) |

`fleet start` 옵션 (하네스는 `claude` 또는 `opencode`. `하네스:`를 생략하면 그 역할에 설정된 하네스)

| 옵션 | 뜻 |
|---|---|
| `--supervisor [하네스:]모델` | Supervisor |
| `--workers 하네스:모델=개수,...` | Worker 묶음을 통째로 바꾼다. 예: `--workers claude:opus=2,claude:sonnet=2,opencode:vllm-deepseek/deepseek-v4.1-flash=2`. 역할은 설정의 역할 순서를 자리대로 나눠 준다 |
| `--workers N` | 설정의 묶음 비율을 유지해 N명으로 맞춘다. 남는 자리는 앞 묶음부터 채우고, 줄일 때는 뒤 묶음부터 준다 |
| `--worker [하네스:]모델` | (옛 옵션) 모든 묶음의 모델을 바꾼다 |
| `--no-advisor` / `--no-attach` | Advisor 없이 / 화면을 붙이지 않고 시작 |

사용자가 직접 개입하는 방법은 세 가지다.
- 해당 pane에서 바로 입력한다.
- `fleet send worker-02 "..."`로 메시지를 보낸다.
- 승인 요청에 응답한다. 승인 대기 중인 pane은 herdr에서 blocked로 표시된다.

## 4. 설정

설정은 네 층을 차례로 병합한다. 뒤 층이 앞 층을 덮는다.

1. **내장 기본값** (fleet 안의 `DEFAULT_CONF`): Claude Code Supervisor + Advisor + Worker 6(opus 2, sonnet 2, haiku 2)
2. **공용**: `$FLEET_CONFIG_DIR` > `$XDG_CONFIG_HOME/fleet` > `~/.config/fleet` 중 앞에서부터 처음 정해진 폴더의 `config.json`
3. **프로젝트**: `<프로젝트 루트>/.fleet/config.json` (git 저장소면 그 루트)
4. **실행 옵션**: `fleet start`의 옵션 (그 팀에만)

- **병합 규칙**: 객체는 키 단위로 깊게 병합한다. 배열(`groups`, `roles`, 도구 목록)은 통째로 바꾼다.
- **역할 지침도 같은 순서다**: `<프로젝트 루트>/.fleet/prompts/<supervisor|advisor|worker>.md`가 있으면 그것을, 없으면 공용 `prompts/`를 쓴다.
- **상태 폴더**: `$FLEET_DATA_DIR` > `$XDG_DATA_HOME/fleet` > `~/.local/share/fleet`. 한 계정을 여러 사람이 쓰는 서버에서 서로 분리할 때 바꾼다.
  - ⚠️ 셸 설정에서 `XDG_DATA_HOME`이나 `XDG_CONFIG_HOME`을 새로 켜면 fleet이 다른 폴더를 본다. 그러면 기존 팀과 설정을 찾지 못한다. 켤 때는 기존 폴더를 그 위치로 옮기거나 `FLEET_DATA_DIR`/`FLEET_CONFIG_DIR`로 기존 경로를 고정한다.
- **검사**: 팀을 시작할 때(`fleet start`, `fleet worker add`, `fleet config set`, `fleet doctor`) 구성을 검사한다. 모르는 하네스, 모델 누락, Worker 수 합이 `maxCount` 초과면 어느 파일의 어느 키인지 밝히고 멈춘다. 메시지 배달처럼 팀이 도는 중에 쓰는 명령은 검사하지 않는다. 설정을 잘못 고쳐도 돌고 있는 팀의 통신은 멈추지 않는다.

예 (공용 `config.json`):

```json
{
  "supervisor": {"harness": "claude", "model": "default"},
  "advisor":    {"enabled": true, "harness": "claude", "model": "default"},
  "workers": {
    "maxCount": 8,
    "groups": [
      {"harness": "claude",   "model": "opus",   "count": 2, "roles": ["implementation", "implementation"]},
      {"harness": "opencode", "model": "vllm-deepseek/deepseek-v4.1-flash", "count": 4,
       "roles": ["implementation", "testing", "review"]}
    ]
  }
}
```

| 키 | 기본값 | 의미 |
|---|---|---|
| `supervisor.harness` / `model` | `claude` / `default` | `claude`의 `default`는 Claude Code 기본 모델이다. 다른 값(`opus`, `sonnet`, `claude-opus-5-5` 등)은 `--model`로 넘긴다. `opencode`는 `provider/model` 형식이고 `#variant`도 붙일 수 있다 |
| `advisor.enabled` | true | false면 Advisor 없이 시작한다 |
| `advisor.harness` / `model` | `claude` / `default` | Advisor는 파일을 못 고치게 해야 하므로 `claude`만 된다(8절) |
| `advisor.maxConsultationsPerTask` / `maxDiscussionRounds` | 5 / 3 | 넘으면 `fleet ask`가 거절한다 |
| `advisor.replyTimeoutSec` | 900 | 이 시간 안에 답이 없으면 요청자에게 시스템 메시지를 보낸다(무한 대기 방지) |
| `workers.groups` | opus 2, sonnet 2, haiku 2 (모두 claude) | Worker 묶음 목록. 묶음마다 `harness`, `model`, `count`, `roles`. Worker 번호는 묶음 순서대로 매긴다(위 기본값이면 01·02=opus, 03·04=sonnet, 05·06=haiku). `roles`가 `count`보다 짧으면 남는 Worker는 `general` |
| `workers.maxCount` | 8 | 동시에 띄울 수 있는 Worker 수 상한. 팀을 시작할 때 Worker 화면을 (개수/2)열 x 2행 격자로 같은 크기로 만든다 |
| `permissions.<supervisor\|advisor\|worker>` | advisor만 아래 목록, 나머지는 `{}` | `allowedTools`, `disallowedTools`. 그 역할의 Claude Code 구성원에 `--allowedTools`/`--disallowedTools`로 넘긴다(8절) |
| `orchestration.allowWorkerCommunication` | true | Worker끼리 직접 메시지를 주고받을지 |
| `orchestration.messageDeliveryTimeoutSec` | 3600 | 받는 쪽이 이 시간 동안 바쁘면 메시지를 큐에 남기고 기록한다 |
| `orchestration.maxTaskAttempts` | 3 | 같은 작업을 다시 할당할 수 있는 상한 |
| `recovery.resumeInterruptedTasks` | false | 중단된 작업을 자동으로 다시 할당하지 않는다. Supervisor가 상태를 확인하고 결정한다 |

- **옛 형식도 그대로 동작한다**: `workers.harness`, `workers.model`, `workers.defaultCount`, `workers.defaultRoles`만 있고 `groups`가 없는 파일은 읽을 때 묶음 1개로 바꾼다. 빠진 값은 앞 층의 옛 키, 그것도 없으면 옛 기본값(`opencode`, 4개, implementation·implementation·testing·review)으로 채운다. 이 변환은 파일마다 병합 전에 한다. 그래서 내장 기본값의 Claude 묶음이 옛 설정을 덮지 않는다. 같은 파일에 `groups`가 있으면 옛 키는 무시한다.
- **바뀐 설정의 적용 범위**: 새로 만드는 팀과 새로 추가하는 Worker부터 적용된다. 이미 만든 구성원은 DB에 저장된 하네스·모델로 되살아난다. 단, `permissions`는 구성원을 다시 띄울 때마다 지금 설정을 읽는다.
- **예**: 이 프로젝트만 Worker 구성을 바꾸려면 `fleet config set --project workers.groups '[{"harness":"claude","model":"sonnet","count":3}]'`. 이번 팀에만 바꾸려면 `fleet start --workers claude:sonnet=3`.

## 5. 엔드포인트·모델 추가 — `~/.config/opencode/opencode.jsonc`

OpenCode **v2 형식**이다. opencode.ai/docs에 있는 v1 형식(`provider`/`npm`/`options`)과 다르다.
엔드포인트 값은 VS Code `chatLanguageModels.json`에서 가져왔다.

1. `providers`에 항목을 추가한다. `package`는 `"@opencode/ai/providers/openai-compatible"`, `settings.baseURL`은 `http://HOST:PORT/v1`, `models.<서빙 모델 ID>`에는 `limit.context`/`limit.output`, `capabilities`, `compatibility.reasoningField`(vLLM은 `"reasoning"`)를 적는다.
2. `policies`에 `{"action":"provider.use","resource":"<새 provider id>","effect":"allow"}`를 **추가해야 쓸 수 있다**. 외부 모델을 막으려고 기본이 전부 deny다.
3. `fleet doctor`로 등록과 접속을 확인한다.
- provider id로 `vllm`은 쓰지 않는다. 내장 자동 탐색 플러그인과 이름이 겹친다.
- 서버에 API 키가 필요해지면 해당 provider의 `settings`에 `"apiKey": "{env:VLLM_API_KEY}"`처럼 환경변수 참조로 넣는다. config.json에는 키를 쓰지 않는다.

## 6. 재접속·종료·복원

| 상황 | 결과 | 할 일 |
|---|---|---|
| Ghostty를 ⌘Q로 끄거나 herdr 클라이언트가 죽음 | 서버와 모든 에이전트가 같은 PID로 계속 돈다 | `fleet` 또는 `fleet attach` |
| herdr 서버가 꺼지거나 재부팅됨 | 프로세스는 사라진다. 대화(OpenCode DB, Claude 세션)와 fleet 상태는 남는다 | `fleet`을 실행하면 workspace가 없는 걸 감지해 복원한다. `fleet resume`도 같다 |
| `fleet stop` | 팀을 일부러 끈 상태다. 다음 `fleet` 실행 때 자동으로 되살리지 않고 묻는다 | `fleet resume` |

- **복원 후 작업**: 진행 중이던 작업은 `interrupted`로 바뀐다. Supervisor에게 git 상태를 확인하고 다시 할당하라는 메시지가 간다. 완료된 작업은 다시 할당하지 않는다.
- **herdr 자체 복원은 꺼 뒀다**: `~/.config/herdr/config.toml`의 `resume_agents_on_restore = false`다. herdr가 직접 되살리면 고정 인자(`opencode --session id`)로만 띄워서 모델·지침·환경이 빠진다. 그래서 복원은 fleet이 맡는다.
- **자동 시작 없음**: 재부팅 후 herdr를 자동으로 띄우지 않는다. 필요할 때 `fleet`을 실행하면 서버부터 띄운다.

- **팀은 `fleet stop`으로 끈다**: herdr에서 workspace를 직접 닫으면(`Ctrl+B` 다음 `Shift+D`) fleet은 사용자가 끈 줄 모른다. 그래서 다음 `fleet` 실행 때 자동으로 되살린다.
- **`fleet`은 프로젝트 폴더에서 실행한다**: fleet은 실행한 위치(git이면 그 루트)를 프로젝트로 잡는다. herdr가 처음 띄우는 pane은 홈 폴더에서 열린다. 그래서 그 pane에서 바로 실행하면 홈 폴더가 프로젝트가 된다.

- **pane 안에서 `/clear`(Claude)나 `/new`(OpenCode)를 해도 된다**: fleet이 바뀐 세션을 따라간다(`fleet status` 등 실행 시 맞춤). 이전 대화는 디스크에 남으므로, 완전히 지우려면 `fleet reset <agent>`를 쓴다.

## 7. 프로세스 정리 방식

- **에이전트 표시**: 모든 에이전트 pane은 환경변수 `FLEET_TEAM=<팀>`, `FLEET_AGENT=<이름>`을 갖는다. 자식 프로세스(OpenCode 내부 서버, 셸 도구 명령)도 이 값을 물려받는다.
- **pane 닫기**: `pane close`/`workspace close`는 pane의 프로세스 세션에 HUP→TERM→KILL을 보낸다.
- **남은 프로세스 정리**: pane을 닫은 뒤 환경변수까지 보여주는 `ps`(macOS `ps -E`, Linux `ps e`)로 그 팀(또는 그 에이전트)의 표식이 있는 프로세스를 다시 찾아 TERM→KILL한다. 다른 팀, 사용자 셸, vLLM 서버는 표식이 없어서 건드리지 않는다. 전역 `pkill`은 쓰지 않는다.
- **LLM 요청 취소**: OpenCode 프로세스가 끝나면 HTTP 연결이 끊긴다. vLLM은 연결이 끊긴 요청의 생성을 멈춘다.
- **확인**: `fleet doctor`가 멈춘 팀의 남은 프로세스를 검사한다.
- **대화 DB 분리**: OpenCode v2는 중간에 끊긴 작업을 DB에 남겨 두었다가, 같은 DB를 여는 서버(평소 `opencode`가 띄우는 공용 백그라운드 서비스 포함)에서 이어 실행한다. 그래서 fleet 에이전트는 별도 DB(`<상태 폴더>/opencode.db`)를 쓴다. fleet은 공용 서비스를 띄우는 `opencode` 명령을 실행하지 않는다.
  - 2026-11-29: 끈 팀이 이 경로로 스스로 다시 켜진 일이 있어서 이렇게 바꿨다.

## 8. 보안·외부 통신

- **Claude Code 구성원은 모두 외부(Anthropic)로 데이터를 보낸다.** Supervisor든 Worker든 Advisor든, 하네스가 `claude`면 그 구성원이 읽은 코드와 받은 메시지가 외부 서비스로 간다.
  - **전부 로컬 모델로 돌리려면**: supervisor와 모든 workers 묶음의 `harness`를 `opencode`로 두고 `advisor.enabled`를 `false`로 한다. `fleet start --no-advisor`도 같다.
  - `fleet send`/`fleet ask`는 받는 쪽 하네스가 `claude`면 비밀정보처럼 보이는 문자열(키, 개인키, password= 등)이 있을 때 보내지 않는다. 단순 패턴 검사라 완벽하지 않다. 보내는 쪽 구성원이 읽은 파일까지 막지는 못한다.
- **OpenCode 구성원**: `policies`로 모든 provider를 막고 vLLM 2개만 허용한다. 실행할 때 끄는 항목은 아래와 같다.
  - `OPENCODE_DISABLE_FREE_MODELS`: 무료 호스팅 모델
  - `OPENCODE_DISABLE_MODELS_FETCH`: models.opencode.ai 카탈로그 조회
  - 업데이트 확인(`OPENCODE_DISABLE_AUTOUPDATE`, `update: disable`)
  - `OPENCODE_DISABLE_CLAUDE_CODE`: ~/.claude의 CLAUDE.md와 skills 불러오기
  - webfetch/websearch 도구 (deny)
  - 로컬 포트 자동 탐색 플러그인
- **권한은 하네스가 아니라 역할로 정한다** (`permissions.<역할>`).
  - Claude Code 구성원에는 `--disallowedTools`/`--allowedTools`로 넘긴다. 목록 밖의 도구는 Claude Code 기본 권한 모드를 그대로 따른다.
  - 기본값: Advisor만 Edit/Write/NotebookEdit 금지, 읽기·git 조회·`fleet send` 등만 미리 허용. Supervisor와 Worker는 비어 있어서 파일을 고칠 수 있다.
  - **프로젝트별로 Advisor 수정 허용**: 그 프로젝트의 `.fleet/config.json`에 아래처럼 쓴다. 목록은 통째로 바뀌므로 기본 허용 목록(`fleet config show`)까지 다시 적는다. 수정 도구를 `allowedTools`에 넣지 않으면 고칠 때마다 승인을 묻는다. 기본 Advisor 지침에는 "파일을 고치지 않는다"가 있으니, 필요하면 `.fleet/prompts/advisor.md`로 그 프로젝트의 지침도 바꾼다.
    ```json
    { "permissions": { "advisor": {
        "disallowedTools": [],
        "allowedTools": ["Read", "Grep", "Glob", "Edit", "Write", "NotebookEdit", "Bash(fleet send:*)", "…기본 목록…", "Bash(python3:*)"] } } }
    ```
  - Claude Code Supervisor/Worker가 `fleet` 명령마다 승인을 묻는다면 `permissions.supervisor`/`permissions.worker`의 `allowedTools`에 `"Bash(fleet:*)"`를 넣는다.
  - OpenCode 구성원의 권한은 `~/.config/opencode/agents/fleet-*.md`와 `opencode.jsonc`의 `permissions`에서 정한다. OpenCode 구성원 역할에 `permissions` 값이 있으면 fleet은 시작을 거부한다(적용되지 않는 설정을 믿지 않게).
  - **Advisor는 `claude`만 된다**: fleet이 OpenCode 구성원의 파일 수정을 막을 방법이 없다(셸 도구로도 파일을 쓸 수 있다). 그래서 `advisor.harness`가 `opencode`면 이유를 출력하고 시작하지 않는다.
- **herdr**: 버전·감지 규칙 확인(herdr.dev)을 껐다. 연동 플러그인은 로컬 소켓만 쓴다. `herdr integration install claude`는 이 계정의 Claude Code 설정 전체에 SessionStart 훅을 넣는다(install.sh가 설치 전에 알린다).
- **위험 명령**: OpenCode 공통 권한에서 sudo, `rm -rf`, `git push`, `git reset --hard`, `git clean`, `pkill`, `killall`은 사람 승인이다. `herdr server`와 `herdr workspace close`는 금지다.
- **자동 승인 없음**: 에이전트끼리 승인 창을 대신 누르지 않는다(지침에 금지). fleet도 승인 키를 보내지 않는다.

## 9. 파일 위치

| 파일 | 내용 |
|---|---|
| `~/.local/bin/fleet` | CLI (Python 3.9 이상, 표준 라이브러리만, macOS·Linux) |
| `~/.config/fleet/config.json`, `prompts/{supervisor,worker,advisor}.md` | 공용 설정, 역할 지침 (4절의 순서로 위치가 바뀔 수 있다) |
| `<프로젝트>/.fleet/config.json`, `.fleet/prompts/*.md` | 프로젝트 설정, 프로젝트 역할 지침 (있을 때만) |
| `~/.local/share/fleet/fleet.db`, `fleet.log`, `teams/<팀>/agents/*.md` | 상태 DB, 로그, 에이전트별 지침(신원 + 팀 구성표 + 역할) |
| `~/.local/share/fleet/opencode.db` | fleet 에이전트 전용 OpenCode 대화 DB(`OPENCODE_DB`). 평소 쓰는 opencode DB와 분리 |
| `~/.config/opencode/opencode.jsonc` | provider, 정책, 공통 권한 |
| `~/.config/opencode/agents/fleet-{supervisor,worker}.md` | OpenCode 에이전트(권한만 있고 모델 없음) |
| `~/.config/opencode/skills/fleet/SKILL.md` | 에이전트용 fleet 명령 레퍼런스 |
| `~/.config/opencode/{plugins/herdr-agent-state.js, herdr-tui-session.js, herdr-opencode/, tui.jsonc, cli.json}` | herdr OpenCode 연동(herdr가 설치) |
| `~/.config/opencode/cli.json`의 `session`, `keybinds` | OpenCode 화면 설정(thinking·verbosity·tps)과 단축키: `Ctrl+X` `v` = 표시 상세도 순환(low→medium→high), `Ctrl+X` `h` = thinking 표시 켜기/끄기 |
| `~/.claude/hooks/herdr-agent-state.sh` + `~/.claude/settings.json`의 SessionStart 훅 | herdr Claude 연동 |
| `~/.config/herdr/config.toml` | herdr 설정(외부 확인 끔, 자체 복원 끔, 알림 켬) |
| `~/.zprofile` | `~/.local/bin`을 PATH에 추가 |
| `~/.local/share/fleet/backups/<시각>/` | 변경 전 백업(opencode 폴더, claude settings.json, herdr 폴더, zprofile) |

fleet은 프로젝트 폴더에 파일을 만들지 않는다. `.fleet/`은 사용자가 만들 때만 있다(`fleet config set --project`가 만드는 경우 포함).

## 10. 문제 해결

- **`fleet doctor` 먼저**: 엔드포인트 HTTP 200, 연동 current, 모델 등록을 확인한다.
- **에이전트가 메시지를 안 받음**: `fleet status`에서 queued 수와 STATE를 본다. blocked면 그 pane에서 승인한다. 화면에 승인 창이 떠 있는데 idle로 보이는 경우가 있다. herdr가 모르는 창은 idle로 표시되기 때문이다. 직접 pane을 확인한다.
- **첫 요청이 2초 늦음**: vLLM 호스트 이름이 IPv6로도 잡히는데 서버는 IPv4만 받는다. 첫 연결이 한 번 거부되고 재시도한다. 거슬리면 baseURL을 IPv4 주소로 바꾼다(주소가 바뀌면 다시 고쳐야 한다).
- **pane이 사라졌는데 상태가 running**: `fleet`/`fleet status`가 맞춰 주고 사라진 에이전트를 `lost`로 표시한다. `fleet resume`으로 되살린다.
- **팀을 완전히 지우기**: `fleet delete`. 팀 기록과 구성원들의 대화 기록까지 지운다. 되돌릴 수 없다.

## 11. 되돌리기 (설치 전 상태로)

설치 스크립트는 기존 파일을 바꿀 때 `~/.local/share/fleet/backups/<시각>/`에 백업한다. 이 맥의 첫 설치 때는 그 폴더 안의 `LATEST`가 가리키는 백업을 쓴다.

```bash
fleet stop                                   # 실행 중인 팀마다
herdr server stop
herdr integration uninstall opencode; herdr integration uninstall claude
B=$(cat ~/.local/share/fleet/backups/LATEST)
cp "$B/claude-settings.json" ~/.claude/settings.json
rm -rf ~/.config/opencode && cp -a "$B/opencode" ~/.config/opencode
rm -f ~/.config/herdr/config.toml
cp "$B/zprofile" ~/.zprofile
rm -rf ~/.local/bin/fleet ~/.config/fleet ~/.local/share/fleet
brew uninstall herdr opencode; brew uninstall --cask claude-code   # 프로그램까지 지울 때
```

## 12. 공개 Skill(aerain/herdr-agent-orchestration)을 쓰지 않은 이유

소스 전체를 검토했다. 쓰지 않은 이유는 다음과 같다.
- 작성 기준이 herdr 0.7.5와 OMP 중심이다.
- 에이전트 재사용·중복 방지가 없다. Worker에서 Supervisor로 메시지를 보낼 수 없다(보고는 파일로만 한다). 재시작 후 복원도 없다.
- 위험한 안내가 들어 있다. 승인 우회 옵션, Claude `acceptEdits` 기본값, `send-keys`로 승인창 통과, `git add -A && git commit` 예시가 그 예다.
- 설치 도구(`npx skills`)가 skills.sh로 텔레메트리를 보낸다.

그래서 설치하지 않고, 필요한 규칙만 `~/.config/opencode/skills/fleet/SKILL.md`와 역할 지침에 직접 넣었다.
