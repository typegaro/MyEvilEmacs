# MyEvilEmacs

Vanilla Emacs 30+ with Evil, project navigation, and coding agents in terminal
splits.

## Install

On a machine with no existing `~/.emacs.d`:

```sh
git clone git@github.com:typegaro/MyEvilEmacs.git ~/.emacs.d
emacs
```

Emacs installs its Lisp packages on the first launch. To try the config without
replacing another one, clone it elsewhere and use `emacs --init-directory /path/to/clone`.

The config doesn't install system tools. Put these on Emacs's `PATH` for the
features you use:

- `git` and `rg` for project navigation, Magit, and live grep.
- `claude`, `codex`, or `opencode` for agent terminals. Sign in on the new machine.
- `cmark-gfm` for GitHub-style Markdown preview. `SPC m p` uses Emacs's HTML
  reader and requires an Emacs build with libxml2. `SPC m b` uses embedded
  WebKit and requires a graphical Emacs build with xwidgets.
- Your language servers for Eglot and, optionally, Tree-sitter grammars. ESLint
  uses the project's own `node_modules/.bin/eslint`.
- Optional: Hunspell and your dictionaries; Mononoki Nerd Font and Noto Sans CJK JP.

### Nix on x86-64 Linux

The flake pins Nixpkgs and supplies Emacs, the grammars, the renderer, the agent
CLIs, and the language servers. It doesn't require a NixOS rebuild.

```sh
profile="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/emacs-dev"
mkdir -p "$(dirname "$profile")"
nix build --no-link --profile "$profile" "$HOME/.emacs.d#default"
"$profile/bin/emacs-dev"
```

Use `"$profile/bin/emacs-webkit"` for the optional WebKit preview.

## Where to make changes

| File | Settings |
| --- | --- |
| `init.el` | Package bootstrap and module order |
| `lisp/editor.el` | Theme, Evil, completion, Dired, windows, and tabs |
| `lisp/projects.el` | `project.el`, Magit, Eat, and agent launchers |
| `lisp/code.el` | Major modes, Eglot, Flymake, and Tree-sitter |
| `lisp/markdown.el` | Markdown reader and WebKit preview |
| `lisp/writing.el` | Org notes, agenda, capture, and spelling |
| `dev-profile.nix` | Nix system tools and launchers |

Put machine-specific settings in `local.el` (ignored by Git). For example:

```elisp
(setq garo/projects-directory (expand-file-name "~/src/")
      garo/org-directory (expand-file-name "~/notes/"))
```

The defaults are `~/Prj/` and `~/Org/`. `SPC h r` reloads the config.
Keep notes and agent credentials on their own; only the config belongs here.
