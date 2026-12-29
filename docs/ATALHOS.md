# Usando o Emacs

`C-x` é Ctrl+x, `M-x` é Alt+x e `C-c l a` é Ctrl+c, solte, `l`, `a`.

**Perdeu-se?** `C-g` cancela qualquer coisa. Digite um prefixo (`C-x`, `C-c`,
`C-h`) e espere: aparece a lista de opções. Para o tutorial oficial, `C-h t`.

A marca ★ indica o que esta configuração acrescenta. O resto é Emacs puro e vale
em qualquer máquina.

## A cultura em um minuto

O Emacs é anterior ao `Ctrl+C`/`Ctrl+V`, por isso usa outros nomes:

| Emacs | Em outros editores |
|---|---|
| *kill* / *yank* | recortar / colar |
| *point* / *mark* / *region* | cursor / início da seleção / seleção |
| *buffer* | arquivo ou texto aberto |
| *window* | divisão da tela |
| *frame* | a janela do sistema |
| *minibuffer* | a linha de baixo, onde ele faz perguntas |

Três hábitos ajudam muito:

1. **Deixe o Emacs aberto** e abra tudo dentro dele, em vez de abrir e fechar.
2. **Pergunte a ele** (`C-h k`, `C-h f`) antes de procurar na internet.
3. **Não decore tudo.** Use `M-x` e o nome do comando; se houver atalho, ele
   aparece ao lado.

Mouse e setas funcionam. Use à vontade enquanto aprende.

## O Emacs explica a si mesmo

| Tecla | O que faz |
|---|---|
| `C-h k` | o que esta tecla faz? |
| `C-h f` / `C-h v` | documentação de função / variável |
| `C-h m` | atalhos do modo atual |
| `C-h i` | manuais completos |
| `M-x` | roda qualquer comando pelo nome |

## Navegar pelo texto

A lógica: `C-` move pouco, `M-` move mais. *f*orward, *b*ackward, *n*ext,
*p*revious.

| Tecla | Vai para |
|---|---|
| `C-f` / `C-b` | próxima letra / anterior |
| `M-f` / `M-b` | próxima palavra / anterior |
| `C-n` / `C-p` | linha de baixo / de cima |
| `C-a` / `C-e` | início / fim da linha |
| `M-m` | primeira letra da linha |
| `M-}` / `M-{` | próximo parágrafo / anterior |
| `C-v` / `M-v` | descer / subir uma tela |
| `M-<` / `M->` | início / fim do arquivo |
| `C-M-f` / `C-M-b` | próxima expressão ou parêntese / anterior |
| `C-M-a` / `C-M-e` | início / fim da função |
| `M-g g` | linha de número N |
| `C-l` | centralizar a tela no cursor |
| `C-u C-SPC` | voltar para onde você estava |

`C-u 8 C-n` repete: desce 8 linhas. Os números à esquerda são relativos justamente
para isso.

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

## Selecionar, copiar e colar

1. `C-SPC` marca o início.
2. Mova o cursor com qualquer tecla de navegação.
3. `M-w` copia ou `C-w` recorta.
4. `C-y` cola.

| Tecla | O que faz |
|---|---|
| `C-y` e depois `M-y` | escolher algo copiado antes (*kill ring*) ★ |
| `C-x h` | selecionar tudo |
| `C-k` | recortar até o fim da linha |
| `M-d` / `M-DEL` | recortar a palavra seguinte / anterior |
| `C-x SPC` | seleção em retângulo |
| `C-g` | cancelar a seleção |

Vale entre programas: o que você copia com `M-w` cola fora com `Ctrl+V`, e o que
copia fora cola aqui com `C-y`. No WSL2 isso inclui os programas do Windows.

Com texto selecionado, digitar substitui a seleção ★.

## Editar

| Tecla | O que faz |
|---|---|
| `C-/` | desfazer |
| `C-M-_` | refazer |
| `C-x u` | árvore de undo ★ |
| `M-;` | comentar / descomentar |
| `C-x TAB` | mover o bloco selecionado para os lados |
| `F3`, `F4` | gravar uma sequência de teclas; `F4` de novo a repete |

## Buscar

| Tecla | O que faz |
|---|---|
| `C-s` / `C-r` | buscar para frente / trás; repita para ir ao próximo |
| `RET` / `C-g` (na busca) | ficar aqui / voltar para onde estava |
| `M-%` | substituir, perguntando em cada um (`y`, `n`, `!` para todos) |
| `M-s l` | listar as linhas que combinam, com prévia ★ |

## Projeto e busca

| Tecla | O que faz |
|---|---|
| `C-x p f` | abrir arquivo do projeto digitando parte do nome |
| `C-x p b` | trocar entre buffers do projeto |
| `C-x p p` | trocar de projeto |
| `M-s r` | buscar texto no projeto (ripgrep) ★ |
| `M-g i` | pular para função ★ |
| `C-c c` | compilar o projeto ★ |
| `C-.` | ações sobre o que está no cursor ★ |

Projeto é a pasta que tem um `.git`. Nas listas, digite pedaços em qualquer ordem
separados por espaço: `sec el` acha `mine-security.el` ★.

Para trocar um texto no projeto inteiro: `M-s r`, digite a busca, `C-.` `E` para
jogar o resultado num buffer, `e` para editá-lo como texto e `C-c C-c` para
terminar. Confira e salve os arquivos com `C-x s`.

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

`M-x sly` abre o REPL. Para aprender a linguagem e montar projetos, veja o
[tutorial](COMMON-LISP-TUTORIAL.md).

| Tecla | O que faz |
|---|---|
| `C-c C-c` | compilar a forma atual |
| `C-c C-k` | compilar o arquivo e mostrar os avisos |
| `C-x C-e` | avaliar a expressão antes do cursor |
| `C-c C-z` | ir ao REPL |
| `C-c C-d C-h` | HyperSpec |
| `C-c I` | inspecionar valor |
| `C-c C-m` | expandir a macro |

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
