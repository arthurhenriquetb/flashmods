# Patches Flashmods

Deltas BPS para os três SWFs modificados desta coleção. As bases são as cópias fornecidas pelo autor dos mods. Nenhum SWF original foi incluído nesta pasta.

| Patch | Base compatível | Saída |
| --- | --- | --- |
| Arcuz.bps | Arcuz - Behind the Dark (v1.1) (Unlocked).swf | flash_arcuz.swf |
| Siegius-Arena.bps | siegius-arena-14047.swf | flash_siegius-arena(2).swf |
| Siegius-No-Shadow.bps | siegius(2).swf | flash_siegius-no-shadow.swf |

## Aplicar pelo navegador (sem instalar programas)

1. Baixe `patcher.html` e o arquivo BPS do jogo. Abra o HTML localmente em Chrome, Edge ou Firefox recente.
2. Selecione o SWF base e o BPS correspondente.
3. Clique em **Aplicar patch** e salve o resultado. O SWF resultante estará no formato FWS (sem compressão), com o mesmo conteúdo descomprimido do mod original. A ferramenta opera localmente, sem enviar arquivos.

## Aplicar com Python 3 (reconstrução CWS)

Baixe a pasta inteira e mantenha o script, o manifest e os BPS juntos. Execute, usando o arquivo original como argumento:

```bash
python apply_patch.py "caminho/do/original.swf"
```

Opcionalmente, escolha outro destino com `-o "mod.swf"`. O script identifica a base pelo SHA-256, verifica o patch, valida o resultado FWS e tenta recriar o CWS byte a byte. Se a versão local de zlib gerar uma compressão diferente, salva o FWS íntegro com aviso. O original nunca é sobrescrito.

## Formato e verificação

Os BPS são patches padrão **sobre o SWF descomprimido (FWS)**, e não diretamente sobre os bytes CWS. Se usar outro aplicador BPS, descomprima o original primeiro (preservando o cabeçalho SWF com assinatura FWS). As ferramentas incluídas fazem isso automaticamente.

`manifest.json` contém os nomes, tamanhos e hashes SHA-256 das bases, dos patches e dos resultados, tanto em FWS quanto CWS. Os três resultados CWS foram reconstruídos e conferidos byte a byte contra os mods fornecidos. A verificação é binária, não um teste de jogabilidade.
