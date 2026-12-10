# rcmd-ko

**한국어** | [English](README.en.md)

macOS 기본 도구만으로 **우측 Command → 한/영 전환**을 켜고 끄는 CLI.

## 설치

### 1. 받기

**git clone** (업데이트하기 편함)

```bash
git clone https://github.com/yiyeop/rcmd-ko.git ~/.rcmd-ko
mkdir -p ~/.local/bin
ln -sf ~/.rcmd-ko/rcmd-ko ~/.local/bin/rcmd-ko
```

업데이트: `git -C ~/.rcmd-ko pull`

**스크립트 파일만 받기**

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/yiyeop/rcmd-ko/main/rcmd-ko -o ~/.local/bin/rcmd-ko
chmod +x ~/.local/bin/rcmd-ko
```

### 2. PATH 등록

macOS 기본 `PATH`에는 `~/.local/bin`이 없다. 이미 등록돼 있지 않다면 셸 설정에 추가한다.

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
```

### 3. 처음 설정

Karabiner-Elements를 쓰고 있었다면 먼저 종료한다 (둘이 동시에 키보드를 잡으면 충돌).

```bash
rcmd-ko setup     # 단축키 등록 + on
rcmd-ko status    # 확인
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

## 트러블슈팅

### `rcmd-ko: command not found`

대부분 `~/.local/bin`이 `PATH`에 없어서다 (macOS 기본 `PATH`에는 들어있지 않다).

1. 원인 확인

   ```bash
   ls -l ~/.local/bin/rcmd-ko                          # 링크가 있는지
   echo $PATH | tr ':' '\n' | grep -n local/bin        # PATH 에 있는지
   ```

   첫 줄에서 `-> .../.rcmd-ko/rcmd-ko`가 보이는데 두 번째 명령이 아무것도 출력하지 않으면 `PATH` 문제다.

2. `PATH`에 추가

   ```bash
   echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
   rcmd-ko status
   ```

3. 그래도 안 되면

   - 링크가 없다 (`No such file or directory`): 다시 만든다.

     ```bash
     ln -sf ~/.rcmd-ko/rcmd-ko ~/.local/bin/rcmd-ko
     ```

   - 링크는 있는데 실행이 안 된다: `ls -l ~/.rcmd-ko/rcmd-ko`에 실행 권한(`x`)이 있는지 확인하고, 없으면 `chmod +x ~/.rcmd-ko/rcmd-ko`.
   - Homebrew를 쓴다면 `PATH`를 건드리지 않고 이미 `PATH`에 있는 폴더에 링크해도 된다.

     ```bash
     ln -sf ~/.rcmd-ko/rcmd-ko "$(brew --prefix)/bin/rcmd-ko"
     ```

### 우측 ⌘을 눌러도 한/영이 안 바뀐다

- `rcmd-ko status`에서 `karabiner: 실행 중`이면 Karabiner-Elements를 종료한다. Karabiner가 키보드를 잡고 있으면 `hidutil` 매핑이 무시된다.
- `shortcut: 미설정`이면 `rcmd-ko shortcut set`을 실행한다.
- 단축키가 F18로 등록돼 있는데도 반응이 없으면 로그아웃 후 다시 로그인한다 (단축키 즉시 반영이 실패한 경우).

## Karabiner-Elements 완전 삭제 (선택)

종료만으로 충분하지만, 앱·가상 키보드 드라이버·설정까지 모두 지우고 싶다면 [`scripts/uninstall-karabiner.sh`](scripts/uninstall-karabiner.sh)를 쓴다.

```bash
# clone 했다면
bash ~/.rcmd-ko/scripts/uninstall-karabiner.sh

# clone 하지 않았다면: 받아서 내용을 확인한 뒤 실행
curl -fsSL https://raw.githubusercontent.com/yiyeop/rcmd-ko/main/scripts/uninstall-karabiner.sh -o uninstall-karabiner.sh
less uninstall-karabiner.sh
bash uninstall-karabiner.sh
```

- `sudo` 권한이 필요하다. 시스템 확장 비활성화, LaunchDaemon/Agent 제거, 앱·캐시·로그 삭제, `pkgutil` 기록 제거까지 한다.
- **`~/.config/karabiner`(사용자 설정)도 지운다.** 나중에 다시 쓸 수도 있다면 먼저 백업한다.

  ```bash
  cp -R ~/.config/karabiner ~/karabiner-backup
  ```

- 끝나면 재부팅한다. 재부팅 후 `rcmd-ko status`로 매핑이 살아있는지 확인한다.

## 동작 원리

1. `hidutil`로 Right Command(HID `0xE7`)를 F18(`0x6D`)로 리매핑한다. 커널 단에서 처리되어 상주 프로세스가 없다.
2. 시스템 단축키 "입력 메뉴에서 다음 소스 선택"(symbolic hotkey `61`)을 F18로 등록한다.
3. `hidutil` 매핑은 재부팅하면 사라지므로 `on`이 LaunchAgent(`~/Library/LaunchAgents/com.local.rcmd-ko.plist`)를 함께 설치하고, `off`가 제거한다.

## 테스트

단축키 로직은 env로 대상 도메인을 바꿔서 실제 설정을 건드리지 않고 확인할 수 있다.

```bash
RCMD_KO_HOTKEY_DOMAIN=com.local.rcmd-ko.test XDG_CONFIG_HOME=/tmp/rcmd-ko-cfg ./rcmd-ko shortcut set
```
