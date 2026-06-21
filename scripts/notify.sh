#!/bin/bash
# Claude Code가 사용자 응답을 기다리며 멈췄을 때 macOS 알림을 보낸다.
# 알림을 클릭하면 Claude Code가 떠 있는 터미널 앱으로 포커스가 이동한다.
# stdin 으로 Notification hook 의 JSON 이 들어온다.

INPUT=$(cat)

# --- hook payload 파싱 ---------------------------------------------------
if command -v jq >/dev/null 2>&1; then
  NOTIFICATION_TYPE=$(printf '%s' "$INPUT" | jq -r '.notification_type // empty')
  CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // empty')
else
  NOTIFICATION_TYPE=$(printf '%s' "$INPUT" | grep -o '"notification_type"[^,}]*' | sed -E 's/.*:\s*"?([^"]*)"?/\1/')
  CWD=$(printf '%s' "$INPUT" | grep -o '"cwd"[^,}]*' | sed -E 's/.*:\s*"?([^"]*)"?/\1/')
fi

PROJECT=$(basename "${CWD:-$PWD}")

# --- 언어 결정 ----------------------------------------------------------
# 우선순위: OMCS_LANG > macOS 시스템 언어(AppleLanguages) > LANG > en
LANG_CODE="$OMCS_LANG"
if [ -z "$LANG_CODE" ]; then
  LANG_CODE=$(defaults read -g AppleLanguages 2>/dev/null \
    | grep -o '"[a-zA-Z-]*"' | head -1 | tr -d '"')
fi
if [ -z "$LANG_CODE" ]; then
  LANG_CODE="$LANG"
fi
# en_US.UTF-8 / ko-KR 등에서 앞 2글자만 사용
LANG_CODE=$(printf '%s' "$LANG_CODE" | cut -c1-2 | tr '[:upper:]' '[:lower:]')

# --- 메시지(i18n) -------------------------------------------------------
# 새 언어는 case 한 줄씩 추가하면 된다. 미지원 언어는 en 으로 fallback.
case "$LANG_CODE" in
  ko)
    case "$NOTIFICATION_TYPE" in
      permission_prompt) MESSAGE="권한 승인을 기다리고 있어요" ;;
      idle_prompt)       MESSAGE="입력을 기다리고 있어요" ;;
      *)                 MESSAGE="응답을 기다리고 있어요" ;;
    esac
    ;;
  *)
    case "$NOTIFICATION_TYPE" in
      permission_prompt) MESSAGE="Waiting for permission approval" ;;
      idle_prompt)       MESSAGE="Waiting for your input" ;;
      *)                 MESSAGE="Waiting for your response" ;;
    esac
    ;;
esac

TITLE="Claude Code · ${PROJECT}"

# --- 포커스시킬 터미널 앱의 bundle id 찾기 -------------------------------
# 1) macOS가 앱 실행 시 설정해 주는 __CFBundleIdentifier 가 가장 정확하다.
# 2) 없으면 TERM_PROGRAM 으로 매핑한다.
BUNDLE_ID="$__CFBundleIdentifier"
if [ -z "$BUNDLE_ID" ]; then
  case "$TERM_PROGRAM" in
    Apple_Terminal) BUNDLE_ID="com.apple.Terminal" ;;
    iTerm.app)      BUNDLE_ID="com.googlecode.iterm2" ;;
    vscode)         BUNDLE_ID="com.microsoft.VSCode" ;;
    WezTerm)        BUNDLE_ID="com.github.wez.wezterm" ;;
    ghostty)        BUNDLE_ID="com.mitchellh.ghostty" ;;
    WarpTerminal)   BUNDLE_ID="dev.warp.Warp-Stable" ;;
    Hyper)          BUNDLE_ID="co.zeit.hyper" ;;
    Tabby)          BUNDLE_ID="org.tabby" ;;
  esac
fi

# --- 알림 전송 -----------------------------------------------------------
# terminal-notifier 가 있으면 클릭 시 -activate 로 해당 앱을 포커스한다.
if command -v terminal-notifier >/dev/null 2>&1; then
  ARGS=(-title "$TITLE" -message "$MESSAGE" -sound Glass)
  if [ -n "$BUNDLE_ID" ]; then
    ARGS+=(-activate "$BUNDLE_ID")
  fi
  terminal-notifier "${ARGS[@]}" >/dev/null 2>&1
else
  # fallback: 기본 알림 (클릭 포커스는 지원 안 됨)
  osascript \
    -e "on run argv" \
    -e "display notification (item 1 of argv) with title (item 2 of argv) sound name \"Glass\"" \
    -e "end run" \
    "$MESSAGE" "$TITLE" >/dev/null 2>&1
fi

exit 0
