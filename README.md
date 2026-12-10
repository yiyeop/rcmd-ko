# rcmd-ko

macOS 기본 도구만으로 **우측 Command → 한/영 전환**을 켜고 끄는 CLI.

## 원리

1. `hidutil`로 Right Command(HID `0xE7`)를 F18(`0x6D`)로 리매핑한다. 커널 단에서 처리되어 상주 프로세스가 없다.
2. 시스템 단축키 "입력 메뉴에서 다음 소스 선택"(symbolic hotkey `61`)을 F18로 등록한다.
3. `hidutil` 매핑은 재부팅하면 사라지므로 `on`이 LaunchAgent(`~/Library/LaunchAgents/com.local.rcmd-ko.plist`)를 함께 설치하고, `off`가 제거한다.

## 설치

```bash
mkdir -p ~/.local/bin
ln -sf ~/workspace/rcmd-ko/rcmd-ko ~/.local/bin/rcmd-ko   # ~/.local/bin 이 PATH 에 있어야 함
```

Karabiner-Elements를 쓰고 있었다면 먼저 종료한다 (둘이 동시에 키보드를 잡으면 충돌).

```bash
rcmd-ko setup     # 단축키 등록 + on
```

## 사용법

| 명령 | 설명 |
|---|---|
| `rcmd-ko setup` | 단축키 등록 + on (처음 한 번) |
| `rcmd-ko on` / `off` | 리매핑 켜기/끄기, 재부팅 후에도 유지 |
| `rcmd-ko toggle` | 전환 |
| `rcmd-ko status` | 리매핑·자동적용·단축키·Karabiner 상태 |
| `rcmd-ko shortcut set` | 단축키 61을 F18로 등록 (원래 값은 `~/.config/rcmd-ko/`에 1회 백업) |
| `rcmd-ko shortcut restore` | 단축키를 원래 값으로 되돌림 |

## 주의

- `hidutil property --set UserKeyMapping`은 매핑 목록 **전체를 덮어쓴다**. 다른 `hidutil` 매핑을 쓰고 있다면 같이 사라진다.
- 단축키 즉시 반영은 비공개 도구 `activateSettings -u`에 의존한다. 반영이 안 되면 로그아웃 후 다시 로그인.
- 매핑은 모든 키보드에 적용된다. 특정 키보드만 원하면 `hidutil property --matching '{"VendorID":..,"ProductID":..}'`로 좁혀야 한다 (미구현).

## 테스트

단축키 로직은 env로 대상 도메인을 바꿔서 실제 설정을 건드리지 않고 확인할 수 있다.

```bash
RCMD_KO_HOTKEY_DOMAIN=com.local.rcmd-ko.test XDG_CONFIG_HOME=/tmp/rcmd-ko-cfg ./rcmd-ko shortcut set
```
