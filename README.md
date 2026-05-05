# Cyber Neovim for Python / FastAPI / ML

Neovim 0.11 + lazy.nvim + uv + FastAPI + PyTorch + Debug(DAP)

Apple Silicon(macOS arm64) 기준으로 완전 재현 가능한 설정

> Ubuntu 사용자는 [INSTALL_UBUNTU.md](./INSTALL_UBUNTU.md)를 참고하세요.

## Features

- Python / FastAPI / ML 개발 최적화
- 알고리즘 문제 풀이 (stdin / multi-case diff)
- 디버깅 (breakpoint, 변수 hover, scopes, UI)
- Cyber / Nerd / Neon 테마
- LSP (Pyright) + 자동완성 (nvim-cmp)
- 저장 시 자동 포맷 (isort -> black)
- NERDTree + Telescope
- Dashboard (시작 화면)

## Environment

| 항목 | 값 |
|------|-----|
| OS | macOS (Apple Silicon arm64) |
| Shell | zsh |
| Terminal | iTerm2 |
| Neovim | 0.11+ |
| Python | uv (`.venv` 자동 감지) |
| Plugin Manager | lazy.nvim |

## Python 환경 자동 감지

LSP(Pyright)는 다음 순서로 Python 경로를 찾습니다:

1. `프로젝트루트/.venv/bin/python` (uv 환경)
2. `python3` (PATH에 있는 것, conda activate 포함)
3. `python`

현재 사용 중인 Python 확인:
```vim
:lua print(vim.lsp.get_clients()[1].config.settings.python.pythonPath)
```

---

## Keymap Cheat Sheet

> Leader 키: `Space`

### 기본

| 키 | 설명 |
|----|------|
| `<leader>w` | 저장 |
| `<leader>q` | 종료 |

### 창 분할 / 이동 / 리사이즈

| 키 | 설명 |
|----|------|
| `<leader>sv` | 세로 분할 |
| `<leader>sh` | 가로 분할 |
| `<C-h/j/k/l>` | 창 이동 (좌/하/상/우) |
| `<A-h/l>` | 창 너비 조절 (-5/+5) |
| `<A-j/k>` | 창 높이 조절 (-2/+2) |

### 파일 탐색 (Telescope / NERDTree)

| 키 | 설명 |
|----|------|
| `<leader>ff` | 파일 검색 |
| `<leader>fg` | 라이브 grep (텍스트 검색) |
| `<leader>fb` | 버퍼 목록 |
| `<leader>fr` | 최근 파일 |
| `<leader>n` | NERDTree 토글 |
| `<leader>nf` | NERDTree에서 현재 파일 찾기 |

### LSP / 진단

| 키 | 설명 |
|----|------|
| `gd` | 정의로 이동 |
| `gr` | 참조 목록 |
| `K` | 호버 (문서 보기) |
| `<leader>rn` | 이름 변경 (rename) |
| `<leader>ca` | 코드 액션 |
| `<leader>e` | 진단 float 열기 |
| `[d` | 이전 진단으로 이동 |
| `]d` | 다음 진단으로 이동 |

### 자동완성 (nvim-cmp)

| 키 | 설명 |
|----|------|
| `<Tab>` | 완성 메뉴 열기 / 다음 항목 선택 |
| `<S-Tab>` | 이전 항목 선택 |
| `<CR>` (Enter) | 선택 확정 |
| `<C-Space>` / `<C-@>` | 수동으로 완성 메뉴 열기 |
| `<C-e>` | 완성 메뉴 닫기 |
| `<C-b>` / `<C-f>` | 문서 스크롤 (위/아래) |

### Python 실행

| 키 | 설명 |
|----|------|
| `<leader>rr` | 현재 파일 실행 (`uv run python`) |
| `<leader>ri` | input.txt를 stdin으로 실행 |
| `<leader>rc` | cases diff 실행 (알고리즘) |
| `<leader>at` | 알고리즘 템플릿 삽입 (빈 파일에서) |
| `<leader>fa` | FastAPI 실행 (`uvicorn main:app --reload`) |

### 디버깅 (DAP)

| 키 | 설명 |
|----|------|
| `<leader>db` | 브레이크포인트 토글 |
| `<leader>dB` | 조건부 브레이크포인트 |
| `<leader>dc` | 계속 (continue) |
| `<leader>do` | Step Over |
| `<leader>di` | Step Into |
| `<leader>dO` | Step Out |
| `<leader>dh` | 변수 호버 |
| `<leader>ds` | Scopes 보기 |
| `<leader>du` | DAP UI 토글 |
| `<leader>dp` | REPL 열기 |
| `<leader>dr` | 재시작 |
| `<leader>dq` | 종료 |

### 테마 변경

| 키 | 설명 |
|----|------|
| `<leader>tc` | Cyberdream |
| `<leader>tt` | Tokyonight Storm |
| `<leader>to` | Oxocarbon |
| `<leader>tm` | Catppuccin Mocha |

---

## Installation

### 1. 필수 시스템 패키지 설치

```bash
# Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Neovim & 필수 도구
brew install neovim git ripgrep fd luajit

# Tree-sitter CLI (필수)
brew install tree-sitter
```

### 2. iTerm2 폰트 설정

```bash
brew tap homebrew/cask-fonts
brew install --cask font-jetbrains-mono-nerd-font
```

iTerm2 설정:
- Font: `JetBrainsMono Nerd Font`
- Size: 13~14
- Use ligatures: ON

### 3. Neovim 설정 설치

```bash
git clone https://github.com/jayChung0302/cyber-nvim.git ~/.dotfiles/nvim
rm -rf ~/.config/nvim
ln -s ~/.dotfiles/nvim ~/.config/nvim
```

### 4. 최초 실행

```bash
nvim
```

플러그인 자동 설치 후:
```vim
:Lazy sync
:TSInstall lua python bash json yaml markdown
```

### 5. Python 프로젝트 설정 (uv)

```bash
uv venv
uv pip install black isort debugpy pyright
```

---

## Troubleshooting

### LSP가 작동하지 않음

```vim
:LspInfo
```
pyright가 attached 상태인지 확인

### 자동완성이 안 됨

1. `:LspInfo`로 LSP 연결 확인
2. Mason에서 pyright 설치 확인: `:Mason`
3. `.venv`가 프로젝트 루트에 있는지 확인

### Tree-sitter 오류

```bash
brew install tree-sitter
```

확인:
```vim
:checkhealth nvim-treesitter
```

### 아이콘이 깨짐

iTerm2에서 Nerd Font 사용 확인:
```bash
ls ~/Library/Fonts | grep -i jetbrains
```

---

## File Structure

```
~/.config/nvim/
├── init.lua          # 진입점
├── lua/
│   ├── settings.lua  # 기본 설정, Python 환경 감지
│   ├── keymaps.lua   # 단축키
│   ├── plugins.lua   # lazy.nvim 플러그인
│   └── lsp.lua       # LSP + 자동완성 설정
└── README.md
```

---

## Checklist

- [ ] Neovim 0.11+ 실행
- [ ] `:Lazy` 에러 없음
- [ ] `:checkhealth nvim-treesitter` OK
- [ ] `:LspInfo`에서 pyright attached
- [ ] `pri` + Tab으로 자동완성 작동
- [ ] 디버깅 브레이크포인트 작동
