# oh-my-claude-stuck

[English](./README.md) · **한국어**

> ### 💤 Claude Code가 멈춰 있는 걸 몰라 시간을 허비한 적 있나요?
> 권한 승인이나 입력이 필요한 순간 macOS 알림이 떠요 — 클릭하면 바로 터미널로 돌아갑니다.

Claude Code가 **권한 승인**이나 **입력 선택**을 기다리며 멈춰있을 때 macOS 알림을 보내는 플러그인입니다.

![알림 예시](./assets/notification-example.png)

> ⚠️ **macOS 전용** — `osascript` / `terminal-notifier` 기반이라 macOS에서만 동작합니다. Linux·Windows에서는 알림이 발생하지 않습니다.

## 동작 방식

Claude Code의 `Notification` hook을 사용합니다. 다음 두 가지 상태에서 알림이 발생합니다.

| notification_type   | 의미                                  |
|---------------------|---------------------------------------|
| `permission_prompt` | 툴 사용 권한 승인을 기다리는 중       |
| `idle_prompt`       | 다음 입력을 기다리며 idle 상태인 중   |

이 두 타입만 매칭하므로(`hooks/hooks.json`의 `matcher`), 평소 작업 중에는 알림이 울리지 않고 **응답이 필요해 막혔을 때만** 알림이 옵니다.

**알림을 클릭하면** Claude Code가 떠 있는 터미널 앱(VS Code / iTerm / Terminal 등)으로 포커스가 이동합니다. 어떤 앱인지는 macOS가 설정해 주는 `__CFBundleIdentifier`로 자동 판별하며, 없을 경우 `TERM_PROGRAM`으로 매핑합니다.

## 의존성

- 클릭 시 포커스 이동에는 [`terminal-notifier`](https://github.com/julienXX/terminal-notifier)가 필요합니다.
  ```bash
  brew install terminal-notifier
  ```
- 설치돼 있지 않으면 기본 `osascript` 알림으로 자동 fallback 합니다(알림은 뜨지만 클릭 포커스는 동작하지 않음).

## 설치

### 1. GitHub에서 설치 (권장)

```bash
# 이 레포를 마켓플레이스로 추가
claude plugin marketplace add dev-jonghoonpark/oh-my-claude-stuck

# 설치
claude plugin install oh-my-claude-stuck@oh-my-claude-stuck-marketplace
```

### 2. 로컬에서 개발/테스트

```bash
# 일회성 실행
claude --plugin-dir /path/to/oh-my-claude-stuck

# 또는 로컬 디렉토리를 마켓플레이스로 추가
claude plugin marketplace add /path/to/oh-my-claude-stuck
claude plugin install oh-my-claude-stuck@oh-my-claude-stuck-marketplace
```

> 설치 후 `/plugin` 메뉴에서 활성화 상태를 확인할 수 있습니다.

## 커스터마이즈

- 알림 문구/소리: `scripts/notify.sh` 의 `MESSAGE`, `sound name "Glass"` 부분 수정
  (사용 가능한 소리: Basso, Glass, Ping, Pop, Hero 등 `/System/Library/Sounds`)
- 매칭 대상: `hooks/hooks.json` 의 `matcher` 수정
  (예: 권한 승인만 알림 받으려면 `"permission_prompt"`)

## 구조

```
oh-my-claude-stuck/
├── .claude-plugin/
│   ├── plugin.json       # 플러그인 매니페스트
│   └── marketplace.json  # 로컬 마켓플레이스 정의
├── hooks/
│   └── hooks.json        # Notification hook 등록
├── scripts/
│   └── notify.sh         # 알림 전송 스크립트
└── README.md
```

## 후원

이 플러그인이 멈춰 있는 터미널 앞에서 시간 낭비하는 걸 막아줬다면, 스폰서가 되어주세요 ☕

<a href="https://github.com/sponsors/dev-jonghoonpark"><img src="https://raw.githubusercontent.com/dev-jonghoonpark/github-style-button-image-generator/refs/heads/main/example/sponsor-button.png" alt="Sponsor" height="32"></a>
