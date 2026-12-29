# Segurança

Verificado em 29/12/2026. Nenhum programa é garantidamente livre de falhas. Este
documento registra o que foi checado, o que foi mitigado e o que sobra.

## De onde vem cada coisa

| Item | Origem | Como é verificado |
|---|---|---|
| Emacs, pacotes, clangd, LLDB, Verilator | GNU Guix, commit fixo | canal autenticado; binários assinados |
| Verible | release oficial da CHIPS Alliance | versão e SHA-256 fixos no `install.sh` |
| gcc, git | Ubuntu/Debian | assinatura do APT |
| SBCL | tag oficial, compilada na máquina | assinatura GPG do mantenedor |
| Quicklisp (o instalador) | quicklisp.org | assinatura GPG |
| Bibliotecas do Quicklisp | quicklisp.org, por HTTP | **hash conferido à mão**, veja abaixo |
| zig, zls | instalados por você em `/opt` | **não verificados aqui** |

**MELPA não é usado**: ele publica direto do Git de cada autor, sem assinatura. O
`package.el` fica restrito a GNU e NonGNU ELPA, com assinatura obrigatória.

## CVEs do Emacs 31.1

A correção oficial de seis deles sai no Emacs 31.2, que em 29/12/2026 ainda era
release candidate. Até lá, `emacs/lisp/mine-security.el` mitiga:

| CVE | Risco | Situação |
|---|---|---|
| CVE-2026-131959 | `.dir-locals.el` executa código ao abrir arquivo | mitigado |
| CVE-2026-96442 | Flymake executa código do arquivo | mitigado: exige projeto confiável |
| CVE-2026-79992, CVE-2026-108976 | nome de arquivo remoto injeta comando (TRAMP) | mitigado |
| CVE-2026-149590 | VHDL executa arquivo do projeto | mitigado: exige projeto confiável |
| CVE-2026-155801 | planilha SES executa código | mitigado: exige projeto confiável |
| CVE-2026-155802 | `M-.` com nome de arquivo malicioso (etags) | mitigado |
| CVE-2026-96269 | *symbol shorthands* executam código | já corrigido no 31.1 instalado |
| CVE-2026-158908 | cabeçalho do Gnus | já corrigido no 31.1 instalado |

As mitigações são contornos em Lisp, não os patches oficiais, e se desligam
sozinhas no 31.2. Cobrem a abertura normal de arquivos. Chamar `M-x vhdl-mode` ou
`M-x ses-mode` à mão num arquivo desconhecido não é bloqueado.

**Quando o 31.2 chegar ao Guix, atualize** (veja o README).

## Trocado por ter CVE aberto

| Saiu | Motivo | Entrou |
|---|---|---|
| GDB | vários abertos, como CVE-2026-13732 | LLDB 23.1.1 |
| vterm | libvterm 0.3.3, CVE-2026-155334 | Eat, só Emacs Lisp |

Os CVEs 2026-13573 e 2026-13574 do LLVM listam as versões 22.1.0 a 22.1.6, não a
23.1.1, e o LLVM contesta que sejam falhas de segurança.

## Como foi checado

Registros do MITRE, avisos da oss-security, rastreador do Debian e
`guix lint -c cve`. Este último não acusou nada, **nem os CVEs conhecidos do
Emacs 31.1**, então não serve como prova sozinho.

## Projetos confiáveis

LSP, linters e build executam código do projeto (um `build.zig`, por exemplo).
Por isso só ligam sozinhos onde você usou `C-c t`. **Não confie em repositório
que acabou de clonar sem olhar.** A lista fica em `~/.emacs.d/custom.el`.

## Cuidados que sobram

- Depurar um programa é executá-lo: use o debugger só nos seus.
- O Quicklisp baixa por HTTP, sem criptografia, e não verifica assinatura.
  [COMMON-LISP.md](COMMON-LISP.md#conferir-o-que-foi-baixado) mostra como comparar
  os hashes por HTTPS. Isso prova que o arquivo é o que o Quicklisp publicou, não
  que o código da biblioteca seja seguro: ela roda com as suas permissões.
- Mantenha o sistema em dia: `sudo apt update && sudo apt upgrade`.
