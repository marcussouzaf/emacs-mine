# SBCL e Quicklisp

O SBCL do APT é antigo (no Ubuntu 24.04, 2.2.9). Aqui a versão nova fica na sua
pasta pessoal, sem `sudo`, ao lado da do APT:

| O quê | Onde |
|---|---|
| SBCL novo | `~/.local/opt/sbcl-VERSÃO`, com link em `~/.local/bin/sbcl` |
| SBCL do APT | `/usr/bin/sbcl`; **não remova**, é ele que compila o novo |
| Quicklisp | `~/.quicklisp`, carregado pelo `~/.sbclrc` |
| Seus projetos | `~/.quicklisp/local-projects/` |

Instalado em 29/12/2026: SBCL 2.7.0 e Quicklisp 2026-12-26.

## Rotina: tem versão nova?

Uma vez por mês está bom. Estes comandos só consultam, não mudam nada:

```bash
# SBCL: a instalada e as três últimas lançadas
sbcl --version
git ls-remote --tags --refs --sort=-v:refname \
  https://git.code.sf.net/p/sbcl/sbcl 'sbcl-[0-9]*' | head -3

# Quicklisp: a instalada e a disponível
awk '/^version:/{print "instalado:", $2}' ~/.quicklisp/dists/quicklisp/distinfo.txt
curl --proto '=https' -fsS https://beta.quicklisp.org/dist/quicklisp.txt \
  | awk '/^version:/{print "disponível:", $2}'
```

| Saiu versão nova de | Faça |
|---|---|
| SBCL | leia as [novidades](https://www.sbcl.org/news.html), sobretudo *incompatible change*, e siga [Instalar ou atualizar o SBCL](#instalar-ou-atualizar-o-sbcl) |
| Quicklisp | siga [Atualizar as bibliotecas](#atualizar-as-bibliotecas) e confira os hashes |

São independentes: dá para atualizar só um. Depois, carregue seus projetos com
`ql:quickload` e rode `tests/run.sh`, que testa o SLY com o SBCL novo.

## As chaves (uma vez por máquina)

```bash
gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys \
  D6839CA0A67F74D9DFB70922EBD595A9100D63CD \
  D7A3489DDEFE32B7D0E7CC61307965AB028B5FF7
```

A primeira é de Christophe Rhodes, que lança o SBCL; a segunda é a do Quicklisp.
O código longo é a **impressão digital**, que identifica a chave. O nome e o
e-mail não provam nada: qualquer um cria uma chave com o nome de outra pessoa.

### Conferir as chaves nos sites oficiais

Não confie só neste guia. Cada comando busca a chave no site do projeto e tem de
repetir a impressão digital; se não mostrar nada, ela não está mais lá:

```bash
curl --proto '=https' -fsS https://www.sbcl.org/keys.html \
  | sed -n '/BEGIN PGP/,/END PGP/p' \
  | sed 's/.*-----BEGIN/-----BEGIN/; s/BLOCK-----.*/BLOCK-----/' \
  | gpg --show-keys --with-colons 2>/dev/null \
  | grep -o D6839CA0A67F74D9DFB70922EBD595A9100D63CD

curl --proto '=https' -fsS https://www.quicklisp.org/beta/ \
  | sed 's/<[^>]*>//g' | tr -d ' \n' \
  | grep -o D7A3489DDEFE32B7D0E7CC61307965AB028B5FF7
```

### Se a assinatura não bater

| O que aparece | O que é | O que fazer |
|---|---|---|
| `Good signature` e a impressão digital certa | tudo certo | continue |
| `WARNING: ... not certified` | você não assinou a chave da pessoa | normal, continue |
| `No public key`, com a impressão digital deste guia | a chave não foi importada | rode o `--recv-keys` acima |
| `No public key`, com **outra** impressão digital | o projeto pode ter trocado de chave | não instale até achar a chave nova anunciada no site oficial; aí atualize este guia |
| `BAD signature` | o conteúdo foi alterado | **não use**; apague e baixe de novo, de preferência em outra rede |
| `key has expired` ou `key has been revoked` | chave vencida ou revogada | não instale; procure o motivo no site oficial |

## Instalar ou atualizar o SBCL

Sai uma versão por mês, em <https://www.sbcl.org/news.html>. Troque o número:

```bash
V=2.7.0
cd "$(mktemp -d)"
git clone --depth 1 --branch sbcl-$V https://git.code.sf.net/p/sbcl/sbcl
cd sbcl
n=$(git verify-tag --raw sbcl-$V 2>&1 \
  | grep -cE 'GOODSIG|VALIDSIG D6839CA0A67F74D9DFB70922EBD595A9100D63CD')
[ "$n" = 2 ] && echo "ASSINATURA OK" || echo "NÃO CONTINUE"
```

**Só siga com `ASSINATURA OK`.** Senão, rode `git verify-tag sbcl-$V` para ver a
mensagem completa e consulte [a tabela](#se-a-assinatura-não-bater).
O comando exige duas coisas: assinatura boa, com chave em dia (`GOODSIG`), e feita
pela chave certa (`VALIDSIG` com a impressão digital).

```bash
SBCL_BUILDING_RELEASE_FROM=HEAD SBCL_MAKE_JOBS=-j8 sh make.sh \
  --prefix="$HOME/.local/opt/sbcl-$V" \
  --xc-host='/usr/bin/sbcl --no-userinit --no-sysinit --disable-debugger'
(cd tests && sh run-tests.sh)     # opcional, alguns minutos
sh install.sh
mkdir -p ~/.local/bin
ln -sfn "$HOME/.local/opt/sbcl-$V/bin/sbcl" ~/.local/bin/sbcl
hash -r
sbcl --version
```

A compilação leva uns 2 minutos. Reinicie o SLY no Emacs (`M-x sly-quit-lisp`,
depois `M-x sly`). Se a versão mostrada for a antiga, saia da sessão e entre de
novo; `type -a sbcl` mostra a ordem.

**Voltar atrás**: aponte o link para outra versão em `~/.local/opt`, ou apague-o
com `rm ~/.local/bin/sbcl` para usar a do APT.

## Instalar o Quicklisp

Só numa máquina que ainda não tem `~/.quicklisp`:

```bash
cd "$(mktemp -d)"
curl --proto '=https' -fsSO https://beta.quicklisp.org/quicklisp.lisp \
  -O https://beta.quicklisp.org/quicklisp.lisp.asc
n=$(gpg --status-fd 1 --verify quicklisp.lisp.asc quicklisp.lisp 2>/dev/null \
  | grep -cE 'GOODSIG|VALIDSIG D7A3489DDEFE32B7D0E7CC61307965AB028B5FF7')
[ "$n" = 2 ] && echo "ASSINATURA OK" || echo "NÃO CONTINUE"
```

Só com `ASSINATURA OK`:

```bash
sbcl --non-interactive --load quicklisp.lisp \
  --eval '(quicklisp-quickstart:install :path "~/.quicklisp/")' \
  --eval '(let ((ql-util::*do-not-prompt* t)) (ql:add-to-init-file))'
```

## Atualizar as bibliotecas

```bash
cp -a ~/.quicklisp ~/.quicklisp-backup-$(date +%F)
sbcl --non-interactive --eval '(ql:update-client :prompt nil)' \
     --eval '(ql:update-dist "quicklisp" :prompt nil)'
```

Isso baixa, mas não executa as bibliotecas. **Confira antes de usar.** Aqui não há
chave: o Quicklisp só assina o instalador, então a conferência é por hash.

**Voltar atrás**: `mv ~/.quicklisp ~/.quicklisp-ruim` e depois
`mv ~/.quicklisp-backup-DATA ~/.quicklisp`. Se está tudo bem há alguns dias, pode
apagar o backup.

### Conferir o que foi baixado

O Quicklisp baixa por HTTP e só verifica o tamanho. Este trecho compara os
índices com os do site por HTTPS e o hash de cada arquivo com o índice:

```bash
cd ~/.quicklisp/dists/quicklisp
base=https://beta.quicklisp.org/dist/quicklisp/$(awk '/^version:/{print $2}' distinfo.txt)
for f in distinfo releases systems; do
  curl --proto '=https' -fsS $base/$f.txt | cmp - $f.txt && echo "ok $f"
done
for a in archives/*; do
  awk -v a="${a##*/}" '$2 ~ "/" a "$" {print $4 "  archives/" a}' releases.txt
done | md5sum -c
```

Espere três `ok` e `OK` em cada arquivo. Arquivos de versões antigas não aparecem
na lista. Repita depois de instalar uma biblioteca nova. O hash publicado é MD5,
que é fraco: protege contra troca no caminho, não contra o próprio site invadido.

## Usar

```lisp
(ql:system-apropos "json")        ; procurar
(ql:quickload :alexandria)        ; baixar e carregar
(ql:uninstall :alexandria)        ; remover
(ql:register-local-projects)      ; achar projeto novo em local-projects
```

No Emacs, `M-x sly` já abre com o Quicklisp carregado.

## Problemas

| Sintoma | Causa e solução |
|---|---|
| `SSL certificate problem` em `downloads.sourceforge.net` | firewall da rede trocando o certificado; use o `git clone` acima e **não** `curl -k` |
| `No rule to make target '8'` | `SBCL_MAKE_JOBS` precisa do `-j`: `-j8` |
| versão com `.HEAD.1-...` | faltou `SBCL_BUILDING_RELEASE_FROM=HEAD` |
| erro estranho ao carregar bibliotecas após atualizar | apague o cache, que é refeito: `rm -r ~/.cache/common-lisp` |
