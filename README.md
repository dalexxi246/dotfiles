# Dotfiles (macOS)

Repositorio personal de configuraciones para macOS gestionado con [Chezmoi](https://www.chezmoi.io/) y Git.

## Índice

- [Estructura del repositorio](#estructura-del-repositorio)
- [Flujo diario de sincronización](#flujo-diario-de-sincronización)
  - [1. Guardar cambios locales en el repo y subirlos al remote (`Sistema -> Repo -> Remote`)](#1-guardar-cambios-locales-en-el-repo-y-subirlos-al-remote-sistema---repo---remote)
  - [2. Agregar un archivo nuevo que aún no está rastreado](#2-agregar-un-archivo-nuevo-que-aún-no-está-rastreado)
  - [3. Bajar cambios del remote y aplicarlos al sistema (`Remote -> Repo -> Sistema`)](#3-bajar-cambios-del-remote-y-aplicarlos-al-sistema-remote---repo---sistema)
- [Gestión de casos especiales](#gestión-de-casos-especiales)
  - [Homebrew (`Brewfile` por perfil)](#homebrew-brewfile-por-perfil)
  - [Fish (Fisher plugins)](#fish-fisher-plugins)
  - [Tmux (TPM)](#tmux-tpm)
  - [Android Studio](#android-studio)
- [Bootstrap en una Mac nueva](#bootstrap-en-una-mac-nueva)
- [Configuración local en esta Mac](#configuración-local-en-esta-mac)

## Estructura del repositorio

El archivo `.chezmoiroot` apunta a `home/` para separar los metadatos del repositorio del estado fuente que Chezmoi proyecta en `$HOME`:

```text
Dotfiles/
├── .chezmoiroot              # Indica a Chezmoi usar home/ como raíz fuente
├── .gitignore
├── AGENTS.md                 # Contexto y lista de herramientas del entorno
├── README.md
├── android-studio/           # Referencias limpias (keymaps, codestyles y PDF)
└── home/                     # Estado fuente de Chezmoi (-> $HOME y ~/Library)
    ├── .chezmoi.toml.tmpl    # Plantilla de configuración (selecciona el perfil de la máquina)
    ├── .chezmoiignore
    ├── .chezmoitemplates/    # Parciales de Brewfile (base, personal, work)
    │   ├── Brewfile.base
    │   ├── Brewfile.personal
    │   └── Brewfile.work
    ├── dot_Brewfile.tmpl     # Compone ~/.Brewfile según el perfil activo
    ├── dot_gitconfig
    ├── dot_p10k.zsh
    ├── dot_tmux.conf
    ├── dot_zshrc
    ├── dot_config/           # fish, ghostty, nvim, omniwm, starship, zed
    └── Library/              # VS Code y Xcode (archivos de configuración limpios)
```

## Flujo diario de sincronización

### 1. Guardar cambios locales en el repo y subirlos al remote (`Sistema -> Repo -> Remote`)

Cuando modificas una configuración en tu Mac (editando el archivo directamente o desde la interfaz de la app):

```bash
# 1. Revisar qué cambió en el sistema respecto al repositorio
chezmoi diff

# 2. Traer los cambios reales del sistema al directorio fuente (home/)
chezmoi re-add

# 3. Revisar, commitear y subir al remote
cd /Users/<usuario>/Local/Documents/Dotfiles
git status
git add -A
git commit -m "chore(scope): describe el cambio"
git push
```

> Alternativa para editar un archivo gestionado directamente desde el repositorio:
> `chezmoi edit ~/.config/ghostty/config` y luego `chezmoi apply`.

### 2. Agregar un archivo nuevo que aún no está rastreado

```bash
chezmoi add <ruta-del-archivo>
```

### 3. Bajar cambios del remote y aplicarlos al sistema (`Remote -> Repo -> Sistema`)

Opción recomendada (con vista previa antes de aplicar):

```bash
cd /Users/<usuario>/Local/Documents/Dotfiles
git pull
chezmoi diff
chezmoi apply
```

O en un solo comando (`pull` + `apply`):

```bash
chezmoi update
```

## Gestión de casos especiales

### Homebrew (`Brewfile` por perfil)

Chezmoi compone el archivo `~/.Brewfile` combinando `home/.chezmoitemplates/Brewfile.base` con el perfil configurado en `~/.config/chezmoi/chezmoi.toml` (`personal`, `work` o `base`).

Instalar o actualizar todo lo declarado para el perfil de la máquina actual:

```bash
brew bundle --global
```

Verificar si falta algún paquete del perfil activo o detectar paquetes instalados fuera del manifiesto:

```bash
brew bundle check --global
brew bundle cleanup --global
```

Para agregar o quitar paquetes, edita el parcial correspondiente en `home/.chezmoitemplates/` (`Brewfile.base`, `Brewfile.personal` o `Brewfile.work`), regenera `~/.Brewfile` y ejecuta Homebrew:

```bash
# Opcional: obtener el formato exacto de un paquete instalado sin sobrescribir el archivo
brew bundle dump --file=-

chezmoi diff
chezmoi apply
brew bundle --global
```

> Importante: No ejecutes `brew bundle dump --force` sobre `~/.Brewfile`, ya que mezclaría las capas y perderías la separación entre `base` y perfiles.

Para cambiar el perfil asignado a una máquina:

```bash
chezmoi init --prompt
chezmoi diff
chezmoi apply
```

### Fish (Fisher plugins)

Solo se versionan los archivos de configuración propios y `fish_plugins` (no `completions/` ni `fish_variables`). Para restaurar plugins:

```bash
fish -c "fisher update"
```

### Tmux (TPM)

Solo se versiona `~/.tmux.conf`. Los plugins de `~/.tmux/plugins/` se instalan mediante TPM (`prefix + I` dentro de Tmux).

### Android Studio

Android Studio crea un directorio nuevo por versión (`~/Library/Application Support/Google/AndroidStudio*`), por lo que la sincronización completa se gestiona mediante **JetBrains Settings Sync**. La carpeta `android-studio/` de este repositorio conserva únicamente referencias limpias (`keymaps/`, `codestyles/` y el PDF de atajos).

## Bootstrap en una Mac nueva

```bash
# 1. Instalar Chezmoi
brew install chezmoi

# 2. Clonar y aplicar dotfiles (detecta .chezmoiroot y pregunta el perfil: personal, work o base)
chezmoi init --apply git@github.com:dalexxi246/dotfiles.git

# 3. Instalar paquetes y aplicaciones de Homebrew según el ~/.Brewfile generado
brew bundle --global

# 4. Restaurar plugins de Fish
fish -c "fisher update"
```

## Configuración local en esta Mac

El archivo local `~/.config/chezmoi/chezmoi.toml` (no versionado) se genera mediante `home/.chezmoi.toml.tmpl` al ejecutar `chezmoi init` y apunta `sourceDir` directamente a este repositorio junto con el perfil activo de la máquina:

```toml
sourceDir = "/Users/<usuario>/Local/Documents/Dotfiles"

[git]
    autoCommit = false
    autoPush = false

[data]
    profile = "personal"
```
