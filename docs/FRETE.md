# Frete por CEP (frota própria)

O app calcula o frete consultando a coleção `shipping_zones` do Firestore.
Cada documento é uma **faixa de CEP** com preço e prazo.

| Campo | Tipo | Descrição |
|---|---|---|
| `name` | string | Nome exibido ao cliente (ex.: "Fortaleza - Centro") |
| `cepStart` / `cepEnd` | string | Faixa de CEP, só números (ex.: `"60000000"`) |
| `price` | number | Valor do frete em reais |
| `freeAbove` | number (opcional) | Subtotal a partir do qual o frete é grátis |
| `deliveryDays` | number | Prazo em dias úteis (0 = mesmo dia) |
| `priority` | number (opcional) | Em faixas sobrepostas vence a maior prioridade |
| `active` | bool | Desliga a região sem apagar |

**Regra de escolha:** entre as faixas ativas que contêm o CEP, vence a de maior
`priority`; empatando, a faixa mais estreita. Assim dá para cadastrar a cidade
inteira e depois exceções por bairro.

Se nenhuma faixa contém o CEP, o app avisa que a loja ainda não entrega lá.

Exemplo pronto para importar: [`frete_exemplo.json`](frete_exemplo.json).
Até o painel administrativo ficar pronto, cadastre pelo console do Firebase.
