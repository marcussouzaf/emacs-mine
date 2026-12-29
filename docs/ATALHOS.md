# Usando o Emacs

`C-x` é Ctrl+x, `M-x` é Alt+x e `C-c l a` é Ctrl+c, solte, `l`, `a`.

**Perdeu-se?** `C-g` cancela qualquer coisa. Digite um prefixo (`C-x`, `C-c`,
`C-h`) e espere: aparece a lista de opções. Para o tutorial oficial, `C-h t`.

A marca ★ indica o que esta configuração acrescenta. O resto é Emacs puro e vale
em qualquer máquina.

## O Emacs explica a si mesmo

| Tecla | O que faz |
|---|---|
| `C-h k` | o que esta tecla faz? |
| `C-h f` / `C-h v` | documentação de função / variável |
| `C-h m` | atalhos do modo atual |
| `C-h i` | manuais completos |
| `M-x` | roda qualquer comando pelo nome |

## Arquivos, buffers e janelas

| Tecla | O que faz |
|---|---|
| `C-x C-f` / `C-x C-s` | abrir / salvar |
| `C-x b` | trocar de buffer, com prévia ★ |
| `C-x C-b` | lista de buffers, por grupo ★ |
| `C-x k` | fechar buffer |
| `C-x 2` / `C-x 3` | dividir embaixo / ao lado |
| `C-x 1` / `C-x 0` | só esta janela / fechar esta |
| `C-x o` ou `M-o` ★ | próxima janela |
| `C-c ←` | desfazer mudança de janelas ★ |
| `F8` ou `C-c d` | árvore de arquivos ★ |
| `C-x d` | Dired |

Na árvore e no Dired: `RET` abre, `+` cria pasta, `R` renomeia, `C` copia, `d`
marca, `x` apaga, `(` mostra detalhes e `C-x C-q` edita os nomes como texto. Na
árvore, `TAB` expande a pasta.

## Editar

| Tecla | O que faz |
|---|---|
| `C-SPC` | começar seleção |
| `C-w` / `M-w` / `C-y` | recortar / copiar / colar |
| `M-y` | histórico do que foi copiado ★ |
| `C-/` | desfazer |
| `C-x u` | árvore de undo ★ |
| `C-s` / `C-r` | buscar para frente / trás |
| `M-%` | substituir |
| `M-;` | comentar |

## Projeto e busca

| Tecla | O que faz |
|---|---|
| `C-x p f` | abrir arquivo do projeto |
| `C-x p p` | trocar de projeto |
| `M-s r` | buscar texto no projeto (ripgrep) ★ |
| `M-s l` | buscar linha no arquivo ★ |
| `M-g i` | pular para função ★ |
| `C-c c` | compilar o projeto ★ |
| `C-.` | ações sobre o que está no cursor ★ |

## Código

| Tecla | O que faz |
|---|---|
| `C-c t` | **confiar no projeto e ligar LSP e linter** ★ |
| `TAB` | indentar / aceitar a sugestão |
| `M-.` / `M-,` | ir à definição / voltar |
| `M-?` | onde é usado |
| `M-n` / `M-p` | próximo erro / anterior ★ |
| `M-g f` ou `C-c l l` | lista de erros ★ |
| `C-c l a` | correções sugeridas ★ |
| `C-c l r` / `C-c l f` | renomear / formatar ★ |
| `M-x dape` | depurar (escolha `lldb-dap`) ★ |

O LSP só liga em projetos em que você confia. Na primeira vez em cada projeto
**seu**, use `C-c t`.

## Common Lisp

`M-x sly` abre o REPL.

| Tecla | O que faz |
|---|---|
| `C-c C-c` | compilar a forma atual |
| `C-c C-k` | compilar o arquivo e mostrar os avisos |
| `C-x C-e` | avaliar a expressão antes do cursor |
| `C-c C-z` | ir ao REPL |
| `C-c C-d h` | HyperSpec |
| `C-c I` | inspecionar valor |
| `C-c M-e` | expandir macro passo a passo |

O Paredit mantém os parênteses sempre equilibrados: `C-→` engole a próxima
expressão, `C-←` devolve, `C-c s` ★ remove os parênteses em volta e `C-k` corta
sem desequilibrar. Se travar algo, `M-x paredit-mode` desliga.

## Verilog / SystemVerilog

| Tecla | O que faz |
|---|---|
| `C-c C-a` / `C-c C-k` | expandir / remover AUTOs (só em projeto confiável) |
| `C-c l f` | formatar com o Verible |

## Git (Magit)

`C-x g` abre o status: `s` prepara, `u` retira, `c c` faz commit (`C-c C-c`
confirma), `P p` envia, `F p` puxa e `?` mostra tudo.

## Outros

`F5` alterna claro/escuro ★, `C-c v` abre o terminal ★ e `F10` abre o menu.
