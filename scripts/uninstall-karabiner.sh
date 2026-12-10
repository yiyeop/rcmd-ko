#!/bin/bash
# Karabiner-Elements 수동 완전 삭제 스크립트 (macOS)
# 사용법: bash uninstall-karabiner.sh

set -u

if [[ "$(uname)" != "Darwin" ]]; then
  echo "macOS에서만 실행하세요."; exit 1
fi

echo "관리자 권한이 필요합니다."
sudo -v || exit 1
# 실행 중 sudo 세션 유지
while true; do sudo -n true; sleep 50; kill -0 "$$" || exit; done 2>/dev/null &

USER_UID=$(id -u)
shopt -s nullglob

echo "==> 1. 가상 키보드 드라이버(시스템 확장) 비활성화"
MANAGER="/Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager"
if [[ -x "$MANAGER" ]]; then
  sudo "$MANAGER" deactivate || echo "   (deactivate 실패 - 계속 진행)"
else
  echo "   매니저 앱 없음 - 건너뜀"
fi

echo "==> 2. LaunchDaemon / LaunchAgent 내리기 및 삭제"
for plist in /Library/LaunchDaemons/org.pqrs.*.plist; do
  label=$(basename "$plist" .plist)
  sudo launchctl bootout system/"$label" 2>/dev/null
  sudo rm -f "$plist" && echo "   삭제: $plist"
done
for plist in /Library/LaunchAgents/org.pqrs.*.plist "$HOME"/Library/LaunchAgents/org.pqrs.*.plist; do
  label=$(basename "$plist" .plist)
  launchctl bootout gui/"$USER_UID"/"$label" 2>/dev/null
  sudo rm -f "$plist" && echo "   삭제: $plist"
done

echo "==> 3. 실행 중인 프로세스 종료"
sudo pkill -f -i 'karabiner' 2>/dev/null
sudo pkill -f 'org.pqrs' 2>/dev/null
sleep 1

echo "==> 4. 앱 및 시스템 파일 삭제"
for p in \
  "/Applications/Karabiner-Elements.app" \
  "/Applications/Karabiner-EventViewer.app" \
  "/Applications/.Karabiner-VirtualHIDDevice-Manager.app" \
  "/Library/Application Support/org.pqrs" \
  "/Library/Caches/org.pqrs" \
  /Library/Preferences/org.pqrs.* \
  /private/var/log/karabiner \
  /var/log/karabiner; do
  if [[ -e "$p" ]]; then
    sudo rm -rf "$p" && echo "   삭제: $p"
  fi
done

echo "==> 5. 사용자 설정/캐시 삭제"
for p in \
  "$HOME/.config/karabiner" \
  "$HOME/.local/share/karabiner" \
  "$HOME"/Library/Preferences/org.pqrs.* \
  "$HOME"/Library/Caches/org.pqrs.* \
  "$HOME"/Library/Application\ Support/org.pqrs* \
  "$HOME"/Library/Saved\ Application\ State/org.pqrs.*; do
  if [[ -e "$p" ]]; then
    rm -rf "$p" && echo "   삭제: $p"
  fi
done

echo "==> 6. 패키지 설치 기록 제거"
for pkg in $(pkgutil --pkgs | grep -i 'org.pqrs'); do
  sudo pkgutil --forget "$pkg" >/dev/null && echo "   forget: $pkg"
done

echo
echo "==> 남은 시스템 확장 확인"
systemextensionsctl list 2>/dev/null | grep -i pqrs || echo "   pqrs 시스템 확장 없음"

echo
echo "완료. 재부팅하세요."
