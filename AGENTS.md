# Dotfiles y configuraciones para un entorno MacOS

En este repositorio se localizan los dotfiles del usuario para ciertas aplicaciones. 

# Aplicaciones utilizadas:

- Android Studio: IDE para desarrollo de aplicaciones moviles para Android.
- Visual Studio Code: Editor de codigo para multiples tecnologias y stacks.
- Zed: Editor de codigo para multiples tecnologias y stacks.
- Xcode: IDE para desarrollo de aplicaciones para entornos Apple.
- OmniWM: Gestor de ventanas tipo Niri y BSPWM (https://github.com/OmniNull/OmniWM).
- Ghostty: Emulador de terminal
- Nvim: Editor de texto en terminal
- Tmux: Multiplexor de terminal
- Fish: Shell de terminal primaria
- Zsh: Shell de terminal alternativa.
- Homebrew: Gestor de paquetes para instalar software en MacOS.
- Chezmoi: Gestor de dotfiles que sincroniza este repositorio con los directorios reales del sistema.

# Perfil del usuario

- El propietario de estos Dotfiles es un desarrollador de software, especializado en desarrollo para Android pero con conocimientos para trabajar y aprender de otras tecnologias.
- El usuario esta aprendiendo a optimizar su flujo de trabajo para depender cada vez menos del Mouse y moverse a un flujo de trabajo centrado en el teclado.
- El usuario tiene buenos conocimientos sobre el uso del sistema operativo MacOS.
- El usuario tiene conocimientos basicos de linea de comandos Unix.

# Instalacion y sincronizacion de Dotfiles en diferentes maquinas

Este repositorio utiliza **Chezmoi** con `.chezmoiroot` apuntando a `home/` para separar los archivos del repositorio (`AGENTS.md`, `README.md`, `android-studio/`) del estado fuente proyectado en `$HOME` y `~/Library`. Los paquetes de Homebrew se gestionan mediante plantillas de Chezmoi en `home/.chezmoitemplates/` (`Brewfile.base`, `Brewfile.personal`, `Brewfile.work`), que `home/dot_Brewfile.tmpl` compone en `~/.Brewfile` según el perfil de la máquina (`personal`, `work` o `base`). Los archivos en el sistema son archivos reales (sin symlinks) sincronizados contra el remoto `git@github.com:dalexxi246/dotfiles.git` (rama `main`).

## Instalacion en una maquina nueva (Bootstrap)

1. Instalar Homebrew (si no esta instalado) y Chezmoi:
   ```bash
   brew install chezmoi
   ```
2. Clonar el repositorio y aplicar las configuraciones al sistema (`.chezmoiroot` se detecta automaticamente y `home/.chezmoi.toml.tmpl` solicitara el perfil: `personal`, `work` o `base`):
   ```bash
   chezmoi init --apply git@github.com:dalexxi246/dotfiles.git
   ```
3. Instalar paquetes, herramientas CLI y aplicaciones declaradas en el `~/.Brewfile` generado para el perfil elegido:
   ```bash
   brew bundle --global
   ```
4. Restaurar plugins gestionados externamente:
   - **Fish (Fisher)**: `fish -c "fisher update"`
   - **Tmux (TPM)**: iniciar Tmux y ejecutar `prefix + I`
5. Verificar el estado final:
   ```bash
   chezmoi doctor
   chezmoi status
   ```
   `chezmoi status` no debe mostrar diferencias pendientes.

> Nota: Si el repositorio ya existe en una ruta local distinta a `~/.local/share/chezmoi` (por ejemplo `/Users/<usuario>/Local/Documents/Dotfiles`), ejecutar `chezmoi init` desde esa ruta o configurar `sourceDir` y `[data] profile` en `~/.config/chezmoi/chezmoi.toml` manteniendo `autoCommit = false` y `autoPush = false`.

## Sincronizacion entre maquinas

| Escenario | Comandos |
| :--- | :--- |
| **Subir cambios locales** (`Sistema -> Repo -> Remote`) | `chezmoi diff` -> `chezmoi re-add` -> `git add -A && git commit -m "chore(scope): ..." && git push` |
| **Rastrear un archivo nuevo** | `chezmoi add <ruta-del-archivo>` |
| **Aplicar cambios desde el remote** (`Remote -> Repo -> Sistema`) | `git pull && chezmoi diff && chezmoi apply` (o `chezmoi update` en un solo paso) |
| **Actualizar `Brewfile`** tras instalar/quitar software | Editar `home/.chezmoitemplates/Brewfile.{base,personal,work}` (usar `brew bundle dump --file=-` como referencia si hace falta) -> `chezmoi diff && chezmoi apply` -> `brew bundle --global` |
| **Cambiar el perfil de una maquina** | `chezmoi init --prompt && chezmoi diff && chezmoi apply` |

## Reglas y casos especiales

- **Control de Git y perfil**: `home/.chezmoi.toml.tmpl` mantiene `autoCommit = false` y `autoPush = false` en `~/.config/chezmoi/chezmoi.toml`; usar siempre commits convencionales.
- **Brewfile generado**: `~/.Brewfile` es un archivo compuesto por Chezmoi (`home/dot_Brewfile.tmpl`); nunca sobrescribirlo con `brew bundle dump --force`.
- **Exclusiones obligatorias**: Nunca versionar secretos, caches ni estado efimero (`completions/` y `fish_variables` en Fish; `globalStorage/`, `workspaceStorage/` y `History/` en VS Code; `Provisioning Profiles/`, `XcodeCloud/` y `*.xcuserstate` en Xcode; `settings-bkp-*.luau` y `*.d.luau` en OmniWM; `conversations/` y backups en Zed).
- **Android Studio**: No gestionar `~/Library/Application Support/Google/AndroidStudio*` con Chezmoi porque la carpeta cambia con cada version del IDE. Usar **JetBrains Settings Sync** y conservar en `android-studio/` solo referencias limpias (`keymaps/`, `codestyles/` y PDF) sin credenciales.
- **Verificacion previa al push**: Revisar `chezmoi diff` y `git diff --cached` antes de commitear para confirmar que no haya credenciales ni archivos temporales.
