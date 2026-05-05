# Cyber Neovim — Ubuntu Installation Guide

Ubuntu 22.04 LTS (jammy) 기준. 22.10+ / 24.04 도 동일 절차.

본 문서는 macOS 위주의 [README.md](./README.md)를 Ubuntu 환경에 맞게 옮긴 것입니다.
키맵 / 기능 / 트러블슈팅은 README를 참고하세요.

---

## 1. Neovim 0.11+ 설치

`apt`의 기본 neovim은 0.6.x로 너무 오래되었기 때문에 **PPA** 또는 **AppImage**를 사용합니다.

### 옵션 A — Unstable PPA (권장)

```bash
sudo add-apt-repository -y ppa:neovim-ppa/unstable
sudo apt update
sudo apt install -y neovim
```

### 옵션 B — AppImage (sudo 없이)

```bash
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage
chmod u+x nvim-linux-x86_64.appimage
mkdir -p ~/.local/bin
mv nvim-linux-x86_64.appimage ~/.local/bin/nvim
# ~/.local/bin이 PATH에 없다면 .zshrc에 추가
```

확인:
```bash
nvim --version | head -1   # NVIM v0.11+ 이어야 함
```

---

## 2. 필수 시스템 패키지

```bash
sudo apt update
sudo apt install -y \
  git \
  ripgrep \
  fd-find \
  build-essential \
  unzip \
  curl \
  python3-venv

# fd-find는 바이너리가 fdfind라는 이름으로 설치됨 — fd로 alias 필요
mkdir -p ~/.local/bin
ln -sf "$(command -v fdfind)" ~/.local/bin/fd
```

> Ubuntu에서는 fd 패키지가 다른 도구와 이름이 충돌해서 `fdfind`로 설치됩니다.
> Telescope / lazy.nvim 등이 `fd`라는 이름을 기대하므로 위처럼 symlink 필요.

---

## 3. Tree-sitter CLI

Homebrew 대신 `npm`으로 설치합니다 (Node.js 필요).

```bash
# Node.js가 없다면 nvm 또는 nodesource로 설치
# (이미 있으면 건너뜀)
sudo apt install -y nodejs npm
# 또는 최신 LTS:
# curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
# sudo apt install -y nodejs

sudo npm install -g tree-sitter-cli
tree-sitter --version
```

---

## 4. JetBrainsMono Nerd Font 설치

Homebrew의 `font-jetbrains-mono-nerd-font` 캐스크 대신 직접 다운로드합니다.

```bash
mkdir -p ~/.local/share/fonts
cd /tmp
curl -L -o JetBrainsMono.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip -o JetBrainsMono.zip -d ~/.local/share/fonts/JetBrainsMono
fc-cache -fv | tail -5
fc-list | grep -i jetbrains | head -3   # 설치 확인
```

### 터미널 폰트 설정

iTerm2 대신 사용 중인 터미널에 따라:

- **GNOME Terminal**: Preferences → Profiles → Text → Custom font → `JetBrainsMono Nerd Font`
- **Alacritty**: `~/.config/alacritty/alacritty.toml`
  ```toml
  [font.normal]
  family = "JetBrainsMono Nerd Font"
  ```
- **WezTerm**: `~/.wezterm.lua`
  ```lua
  config.font = wezterm.font("JetBrainsMono Nerd Font")
  ```
- **Kitty**: `~/.config/kitty/kitty.conf`
  ```
  font_family JetBrainsMono Nerd Font
  ```

---

## 5. uv 설치 (Python 패키지 매니저)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
# 또는 이미 설치되어 있는지 확인
uv --version
```

---

## 6. cyber-nvim 설정 적용

```bash
git clone -b ubuntu-support https://github.com/jayChung0302/cyber-nvim.git ~/.dotfiles/nvim
# main 브랜치를 쓰려면 -b 옵션 제거

# 기존 ~/.config/nvim 백업 (있다면)
[ -e ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak.$(date +%Y%m%d%H%M%S)

# 심볼릭 링크
mkdir -p ~/.config
ln -s ~/.dotfiles/nvim ~/.config/nvim
```

> ⚠️ `~/.config/nvim`이 이미 다른 설정을 가리키는 심볼릭 링크라면
> `rm ~/.config/nvim` 으로 링크만 제거하고 다시 생성하세요 (대상 디렉토리 보존됨).

---

## 7. 최초 실행

```bash
nvim
```

lazy.nvim이 자동으로 플러그인을 설치합니다. 완료 후:

```vim
:Lazy sync
:TSInstall lua python bash json yaml markdown
```

---

## 8. Python 프로젝트 설정 (uv)

```bash
cd <your-project>
uv venv
uv pip install black isort debugpy pyright
```

---

## 9. 검증 체크리스트

- [ ] `nvim --version` → 0.11+
- [ ] `fd --version` → 정상 출력 (symlink 동작)
- [ ] `rg --version` → ripgrep 13+
- [ ] `tree-sitter --version` → 정상 출력
- [ ] `fc-list | grep -i jetbrains` → 폰트 표시
- [ ] `nvim` 실행 시 `:Lazy` 에러 없음
- [ ] `:checkhealth nvim-treesitter` OK
- [ ] `:LspInfo`에서 pyright attached
- [ ] 디버깅 브레이크포인트 작동 (`<leader>db`)

---

## 트러블슈팅

### `fd: command not found`
Ubuntu에서는 `fdfind`로 설치됩니다. 위 2단계의 symlink를 추가하세요.

### Nerd Font 아이콘이 □로 표시
1. 폰트 캐시 갱신: `fc-cache -fv`
2. **터미널을 완전히 재시작** (탭만 닫지 말고 프로세스 종료)
3. 터미널 설정에서 폰트 이름이 정확히 `JetBrainsMono Nerd Font`인지 확인

### `:checkhealth` 에서 clipboard 경고
```bash
sudo apt install -y xclip   # X11
sudo apt install -y wl-clipboard   # Wayland
```

### Mason에서 LSP 설치 실패
```bash
sudo apt install -y unzip wget tar gzip   # Mason이 필요로 하는 도구들
```

### Pyright가 .venv를 못 찾을 때
프로젝트 루트에 `.venv/bin/python`이 존재하는지 확인.
없다면 `uv venv` 실행. README의 "Python 환경 자동 감지" 섹션 참고.
