# SMB 3 no D-Link DNS-320L

Roteiro para trocar o firmware por um que aceita SMB 3. Gravar firmware tem risco: leia tudo antes de começar.

## O que é
O firmware da D-Link é trocado pelo ShareOS 0.4.0-beta.6, derivado do Alt-F. Ele usa o servidor ksmbd e aceita de SMB 2.1 a SMB 3.1.1.
SMB1 deixa de existir: aparelhos antigos que só falam SMB1 (TVs, scanners, Windows XP) perdem o acesso.

É uma versão beta, sem garantia, desenvolvida com IA segundo o próprio projeto. O projeto diz testar cada versão num DNS-320L.

## Arquivos
Os firmwares não estão neste repositório. Baixe cada um da página oficial do projeto:

| Arquivo | Uso |
|---|---|
| [`ShareOS-0.4.0-beta.6-DNS-320L-rev-Ax.bin`](https://github.com/UniqueDroid/ShareOS/releases/download/v0.4.0-beta.6/ShareOS-0.4.0-beta.6-DNS-320L-rev-Ax.bin) | gravar pela página de firmware da D-Link |
| [`ShareOS-0.4.0-beta.6-DNS-320L-rev-Ax.sysupgrade.tar`](https://github.com/UniqueDroid/ShareOS/releases/download/v0.4.0-beta.6/ShareOS-0.4.0-beta.6-DNS-320L-rev-Ax.sysupgrade.tar) | copiar para o pendrive |
| [`Alt-F-1.0-DNS-320L-rev-Ax.bin`](https://sourceforge.net/projects/alt-f/files/Releases/1.0/Alt-F-1.0-DNS-320L-rev-Ax.bin/download) | caminho de volta |
| [`SHA256SUMS`](SHA256SUMS) | conferência |

Para conferir no Windows, rode `Get-FileHash NOME-DO-ARQUIVO` no PowerShell e compare com o `SHA256SUMS`.

O SHA-256 e a assinatura dos arquivos do ShareOS conferem com a chave publicada no repositório. O SHA-1 do Alt-F confere com o publicado no SourceForge.

## Antes de gravar
1. Confira a etiqueta: precisa ser **DNS-320L, H/W A1, A2 ou A3**. Em outra revisão, pare.
2. **Copie todos os dados para outro lugar e abra alguns arquivos da cópia.** O processo não deve tocar nos discos, mas isso não substitui o backup.
3. Anote usuários, pastas compartilhadas, IP e o tipo de volume (separado, RAID 1, RAID 0, JBOD).
4. Baixe do site da D-Link o firmware original da sua revisão, para poder voltar a ele.
5. Se houver uma pasta `ffp` no disco (fun_plug), renomeie para `ffp-orig`.
6. Use cabo de rede e, se possível, nobreak.

## Gravação
1. Copie o `.sysupgrade.tar` para a raiz de um pendrive FAT32 ou exFAT e ligue-o ao NAS.
2. Reinicie o NAS e abra a página de atualização de firmware da D-Link.
3. Escolha o `.bin` do ShareOS e grave. **Não corte a energia.**
4. O NAS reinicia e instala o sistema a partir do pendrive (LED USB laranja piscando rápido, alguns minutos). Depois reinicia de novo.
5. Abra `http://IP-DO-NAS/`, aperte o botão USB da frente e defina a senha de root em até 2 minutos.
6. **Não use o assistente de discos: ele apaga os dados.** Vá em Storage > Drives e use **Take over** em cada partição com dados.
7. Recrie os usuários e as pastas em Shares. A importação automática vale só para quem vem do Alt-F.
8. Deixe desligado o "Compatibility mode (SMB 2.1 at most)", senão o SMB 3 não é usado.

LED laranja piscando devagar significa modo de resgate: confira o pendrive, desligue e ligue o NAS.

## Conferir o SMB 3
No Windows, abra uma pasta do NAS e rode no PowerShell como administrador:

    Get-SmbConnection | Select-Object ServerName, ShareName, Dialect

`Dialect` deve mostrar `3.1.1` (ou outro valor 3.x).

## Voltar
1. No ShareOS: System > Firmware > Install firmware file, escolha o `.bin` do Alt-F, instale e reinicie.
2. No Alt-F, grave o mesmo `.bin` mais uma vez para recuperar os pacotes dele.
3. Para voltar à D-Link, grave o firmware original pela página de firmware do Alt-F.

Se nada iniciar, o aparelho deve abrir o sistema de resgate da D-Link, que aceita o `.bin` do Alt-F.

## Fontes
- https://github.com/UniqueDroid/ShareOS (docs/SWITCHING.md, docs/DEVICES.md)
- https://sourceforge.net/projects/alt-f/files/Releases/1.0/
