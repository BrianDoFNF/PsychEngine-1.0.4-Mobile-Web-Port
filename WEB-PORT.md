# Psych Engine 1.0.4 Mobile — Web (HTML5) port

Este pacote é o código-fonte da Psych Engine 1.0.4 Mobile com o alvo **HTML5** adicionado
(Lime/OpenFL/HaxeFlixel já compilam para JS; faltava adaptar o que depende de sistema
operacional).

> **Status:** as alterações foram feitas por análise estática do código. **Ainda não foram
> compiladas**: o ambiente onde o porte foi feito não tinha Haxe/Lime instalados nem acesso à
> rede para instalar. Espere ajustar alguns erros de compilação no primeiro build.

## Como compilar

```bash
haxelib install lime
haxelib install openfl
haxelib install flixel
haxelib install flixel-addons 3.3.2
haxelib install tjson 1.4.0
haxelib install flxanimate
haxelib run lime setup
lime build html5 -final      # saída em export/web/html5/bin
lime test html5              # abre no navegador
```

Copie a pasta `assets/` do repositório original para esta pasta antes de compilar (ela não
está no ZIP por causa do tamanho). Para compilar sem os arquivos do jogo base:
`lime build html5 -final -DWEB_NO_BASE_GAME`.

## Compilar na nuvem (sem instalar nada)

O arquivo `.github/workflows/web.yml` compila e publica no GitHub Pages:
1. Crie um repositório no GitHub e envie este projeto **junto com a pasta `assets/`**.
2. Em *Settings > Pages*, escolha *Source: GitHub Actions*.
3. Em *Actions > Web (HTML5) > Run workflow*. Ao terminar, o link do jogo aparece no job
   *deploy*, e o build também fica como artefato `webBuild`.

## O que mudou

| Arquivo | Mudança |
|---|---|
| `Project.xml` | Seção `html5`: define `WEB_PORT`, ativa `officialBuild` (arquivos do jogo base) a menos que use `-DWEB_NO_BASE_GAME`, saída em `export/web/html5/bin`, desliga `grig.audio`/`funkin.vis` no web |
| `source/webcompat/*` | **Novo.** `Sys`, `File`, `FileSystem` e um sistema de arquivos virtual (leitura dos assets do build, escrita em memória + `localStorage` para textos pequenos); `FixedThreadPool`/`Mutex` sem threads |
| `source/import.hx` | No JS importa `webcompat.Sys/File/FileSystem` (antes importava `js.html.*`) |
| `states/LoadingState.hx` | Usa o pool sem threads no web; contagem dos jobs de personagens feita antes de executá-los; sem espera ocupada no carregamento não intrusivo |
| `states/PlayState.hx` | A thread de resincronização da música só existe em alvos nativos |
| `states/editors/content/FileDialogHandler.hx` | Abrir arquivo no navegador via `FileReference.load()` (não há caminho real) |
| `debug/FPSCounter.hx` | Memória via `performance.memory` (Chromium) no JS |

## Limitações no web

- **Sem Lua** (`linc_luajit` é nativo), **sem vídeos** (`hxvlc`), **sem Discord RPC**.
- **Sem pasta `mods`** e **sem HScript** no web (`MODS_ALLOWED`/`HSCRIPT_ALLOWED` só em desktop/mobile).
- Os assets são embutidos no build e carregados antes de iniciar: o pacote completo é
  grande (centenas de MB). Reduza `assets/` se for publicar.
- Áudio no web usa `.mp3` (`Paths.SOUND_EXT`); os `.ogg` são excluídos do build.
- Editores (chart etc.) salvam backups no sistema de arquivos virtual; "Salvar" baixa o arquivo.
- Controles de toque funcionam quando o navegador é detectado como mobile (`FlxG.onMobile`).
- Visualizador de áudio do speaker da Abot (`funkin.vis`) fica desligado.
