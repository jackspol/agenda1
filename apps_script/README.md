# Script da planilha (Agenda)

O app lê e grava os compromissos na planilha por este script, publicado como App da Web. A planilha continua privada: só quem tem o endereço do script **e** a senha consegue ler ou gravar.

Aba **Agenda**: ID | Objetivo | Data | Hora | Título | Descrição | Atualizado em

Objetivo: CURTO PRAZO, MÉDIO PRAZO ou LONGO PRAZO (lista suspensa na planilha). Se ficar vazio ou com outro texto, o app mostra o compromisso em curto prazo.

Faça tudo primeiro numa planilha de **teste** (app AGENDA TESTE) e depois na planilha real.

## 1. Planilha

Crie uma planilha nova no Google Planilhas (ex.: "Agenda").

## 2. Colar o script

1. Na planilha: **Extensões → Apps Script**.
2. Apague o conteúdo de `Código.gs` e cole o [Code.gs](Code.gs). Salve.
3. **Configurações do projeto** (engrenagem):
   - marque "Mostrar arquivo de manifesto appsscript.json" e cole o [appsscript.json](appsscript.json) no arquivo que aparecer;
   - em **Propriedades do script**, adicione `SECRET` com uma senha comprida.
4. Volte ao editor, escolha a função **criarAbas** e clique em **Executar**. Autorize: o script só mexe na própria planilha.

## 3. Publicar

1. **Implantar → Nova implantação →** engrenagem **→ App da Web**.
2. Executar como: **eu**. Quem pode acessar: **qualquer pessoa**. É o que permite o celular chamar o script sem login; a senha é que protege.
3. Copie o endereço que termina em `/exec`.
4. Crie `data_config.json` na raiz do app (ou `data_config.teste.json` para o app de teste), a partir do [data_config.example.json](../data_config.example.json):

   ```json
   {"DATA_URL": "https://script.google.com/macros/s/.../exec", "DATA_SECRET": "a senha"}
   ```

5. Gere o APK de novo (`scripts\build-apk.bat`) e instale.

Para atualizar o script depois: **Implantar → Gerenciar implantações → lápis → Versão: Nova versão → Implantar**. O endereço continua o mesmo. Uma "Nova implantação" cria outro endereço, e aí é preciso atualizar o `data_config.json` e gerar o APK de novo.

## O que o script faz

- **read:** devolve todos os compromissos da aba Agenda. O app mostra os de hoje em diante.
- **salvar:** sem ID, adiciona uma linha com o próximo ID (o maior + 1); com ID, altera a linha daquele ID.
- A hora fica como texto (`14:30`), para o Planilhas não transformá-la em data.
- Datas digitadas à mão como texto (`08/12/2026`) também são lidas.
