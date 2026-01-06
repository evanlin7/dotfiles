# Dotfiles Sync（Zsh / Oh My Zsh / Powerlevel10k / SSH / Git）

English README: README.md

这是一套面向开发人员的多机同步配置方案。通过一个 dotfiles 仓库统一管理 Zsh、Oh My Zsh、Powerlevel10k（p10k）、SSH 和 Git 配置，并使用软链将仓库内容部署到 `$HOME`。

## 目录结构

```
.
├── install.sh
├── zsh/
│   ├── .zshrc
│   ├── .p10k.zsh
│   ├── aliases.zsh
│   └── exports.zsh
├── git/
│   ├── .gitconfig
│   └── .gitignore_global
└── ssh/
    ├── config
    └── config.d/
        └── 00-base.conf
```

## 安装

### 新机器

1. 克隆仓库

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
```

2. 运行安装脚本

```bash
chmod +x install.sh
./install.sh
```

3. 让配置生效

```bash
source ~/.zshrc
```

### 脚本会做什么

- 安装（如未安装）
  - Oh My Zsh
  - Powerlevel10k 主题
  - zsh-autosuggestions 插件
  - zsh-syntax-highlighting 插件
- 备份已有配置
  - 备份目录：`~/dotfiles_backups/<timestamp>`
- 建立软链
  - `zsh/.zshrc` → `~/.zshrc`
  - `zsh/.p10k.zsh` → `~/.p10k.zsh`
  - `zsh/*.zsh` → `~/.zsh_extras/*.zsh`
  - `git/.gitconfig` → `~/.gitconfig`
  - `git/.gitignore_global` → `~/.gitignore_global`
  - `ssh/config` → `~/.ssh/config`
  - `ssh/config.d/00-base.conf` → `~/.ssh/config.d/00-base.conf`

## 分层策略（强烈推荐）

### Zsh：共享 + 本机覆盖

- 共享配置（进仓库）
  - `zsh/.zshrc`, `zsh/*.zsh`, `zsh/.p10k.zsh`
- 本机配置（不进仓库）
  - `~/.zshrc.local`

`zsh/.zshrc` 会在最后尝试加载 `~/.zshrc.local`，用于每台机器的 PATH、代理、工作区目录等差异化配置。

### Git：共享 + 本机身份（按仓库地址自动切换）

- 共享配置（进仓库）
  - `git/.gitconfig`, `git/.gitignore_global`
- 本机配置（不进仓库）
  - `~/.gitconfig.local`
  - `~/.gitconfig-identities/github.gitconfig`
  - `~/.gitconfig-identities/bytedance.gitconfig`

仓库内的 `git/.gitconfig` 会：

- 通过 `~/.gitconfig.local` 提供兜底身份（避免首次 commit 报错）
- 通过 `includeIf (hasconfig:remote.*.url:...)` 根据 remote URL 自动选择 GitHub/公司身份

其中 `~/.gitconfig-identities/*.gitconfig` 由安装脚本在本机生成默认值，你可以手动改成真实用户名/邮箱。

仓库内的 `git/.gitconfig` 通过：

```ini
[include]
  path = ~/.gitconfig.local
```

引入本机身份信息与凭据配置。安装脚本会在 `~/.gitconfig.local` 不存在时生成一个空模板。

### SSH：共享基础 + 本机主机清单

- 共享基础配置（进仓库）
  - `ssh/config`
  - `ssh/config.d/00-base.conf`
- 本机私有配置（不进仓库）
  - `~/.ssh/config.d/*.conf`（例如 `10-work.conf`, `20-personal.conf`）

`ssh/config` 会包含 `~/.ssh/config.d/*.conf`：

```sshconfig
Include ~/.ssh/config.d/*.conf
```

建议把具体主机信息放在本机 `~/.ssh/config.d/` 下，避免同步敏感主机名、用户名、端口、私钥路径等信息。

## Powerlevel10k（p10k）

### 字体

为了正确显示图标，建议安装 Nerd Font（推荐 MesloLGS NF）：

https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k

### 自定义主题

运行向导：

```bash
p10k configure
```

如果你希望把向导生成的 `~/.p10k.zsh` 也同步到所有机器，把它拷贝到仓库的 `zsh/.p10k.zsh` 并提交。

## 多机同步

### 共享内容

- 修改仓库内文件（例如 `zsh/aliases.zsh`、`git/.gitconfig`）并 push

### 其它机器更新

```bash
cd ~/dotfiles
git pull
./install.sh
source ~/.zshrc
```

