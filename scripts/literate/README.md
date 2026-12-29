# Página interativa de código literário

`python3 scripts/literate_html.py <arquivo.sv> -o <saida.html> --widgets tcn4 [--title ...]`

Lê os comentários `//` do `.sv` como Markdown (texto, `$math$`, ```mermaid, ```wavedrom) e o código entre eles,
e gera **um único HTML autocontido** (sem rede): matemática em MathML (KaTeX, renderizado na geração), diagramas mermaid
como SVG inline (claro e escuro, via `mmdc` e o Chromium do sistema; `CHROME=...` troca o executável) e as formas de onda
por um renderizador pequeno na própria página. O `.sv` nunca é alterado.

Na página: índice com rolagem sincronizada, busca (`/`, Enter), modo texto/código/ambos, tema claro/escuro, links por
linha (clicar no número copia `#L123`), clique em qualquer identificador mostra declaração, escritas e leituras (por módulo;
escrita/leitura é heurística de texto), estados dos diagramas clicáveis, forma de onda com leitura por ciclo, e o painel
lateral do núcleo `tcn4` (`widgets_tcn4.js`): parâmetros com tamanhos derivados, um tile 4x4 passando pelas 4 etapas com a
aritmética do módulo (arredondamento e wrap em NBITS), agenda por ciclo conforme `NUM_MULT` e passeio pelas 3 FSMs.

Saída versionada: `rtl/conv2x2/doc/tcn4-subexpression-literate.html`. Regenerar depois de mudar o `.sv`.
Limites: a conta do tile não modela `WEIGHT_FRAC_BITS`/`EXTRA_FRAC_BITS`; erro típico contra a convolução direta de até
alguns códigos (arredondamento de G e de cada produto). Não foi testado no visualizador de HTML do Zed; abre em qualquer
navegador (testado no Chromium).
