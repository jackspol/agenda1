# agenda1
Agenda JKS

Agenda de compromissos organizados em três objetivos: **CURTO PRAZO**, **MÉDIO PRAZO** e **LONGO PRAZO**. A tela principal tem uma aba por objetivo, com os compromissos de hoje em diante separados por dia, e o botão **Adicionar compromisso** (objetivo, título, descrição, dia e hora). O título e a descrição também podem ser falados (microfone no campo, como na Ordem de Serviço). Android e Web.

## Estrutura

Feature-first (domain / data / presentation), Riverpod e go_router, a mesma base dos apps Ordem de Serviço, Caveira e Spolapratas:

```
lib/
  core/        config, logging, rede (script da planilha), rotas, tema,
               widgets, datas e voz (ditado)
  features/
    agenda/    objetivos e compromissos: entidades, planilha, dados de
               exemplo, tela principal (abas) e tela de adicionar
```

Cada funcionalidade segue `domain/` (entidades, interfaces), `data/` (planilha e dados de exemplo) e `presentation/` (providers, telas).

Os compromissos ficam numa planilha do Google, lida e gravada por um script do Apps Script ([apps_script/](apps_script/README.md)). Sem `data_config.json`, o app usa dados de exemplo (inventados) que ficam só na memória e somem ao fechar.

## Rodar

```
flutter run -d chrome
flutter test
```

## Build

```
scripts\build-apk-teste.bat     (AGENDA TESTE, com data_config.teste.json)
scripts\build-apk.bat           (app real, com data_config.json)
scripts\install-apk.bat         (ou install-apk-teste.bat)
scripts\logcat.bat              (erros do app no celular, em tempo real)
```

`data_config*.json` (`{"DATA_URL": "...", "DATA_SECRET": "..."}`, modelo em [data_config.example.json](data_config.example.json)) fica fora do git. O app de teste tem outro applicationId (`br.com.spolavori.agenda.teste`), o nome "AGENDA TESTE" e a faixa TESTE na tela.

> Use sempre `--release` no celular: o APK debug é muito maior.

Nunca colocar nomes, telefones ou dados reais no código ou nos testes.
