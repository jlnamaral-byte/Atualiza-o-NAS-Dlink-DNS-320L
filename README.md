# Atualização do NAS D-Link DNS-320L

Material para dar sobrevida a um D-Link DNS-320L (hardware A1, A2 ou A3): SMB 3, VPN IPsec e logo próprio na página do NAS.

| Pasta | O que tem |
|---|---|
| [smb3](smb3/LEIA-ME.md) | roteiro para trocar o firmware da D-Link pelo ShareOS, que aceita SMB 3, e para voltar atrás |
| [ipsec-dial](ipsec-dial/ROTEIRO.md) | plugin para o ShareOS que liga o NAS à VPN IPsec de um roteador TP-Link TL-ER6120, com os fontes |
| [logo](logo) | script que troca o logo da página do ShareOS e restaura o original |

Leia o roteiro inteiro e faça backup antes de gravar um firmware. Tudo aqui é experimental e sem garantia.

## Logo

Copie o [logo-amaral.sh](logo/logo-amaral.sh) para o NAS e rode no terminal do ShareOS:

    sh logo-amaral.sh
    sh logo-amaral.sh restaurar

O segundo comando volta ao logo original.

![Tela de login com o logo](logo/previa.png)

## Origem e licenças

- **ShareOS**: https://github.com/UniqueDroid/ShareOS, GPLv2, derivado do Alt-F. **Alt-F**: https://sourceforge.net/projects/alt-f/, de João Cardoso, GPLv2. Os firmwares não são redistribuídos aqui; o roteiro aponta para os downloads oficiais.
- **ipsec-dial**: GPL-2.0-or-later. O pacote inclui strongSwan 6.2.0 (GPLv2 ou posterior, com a correção em [tun-sem-ipv6.patch](ipsec-dial/fontes/plugin/share/doc/tun-sem-ipv6.patch)), GMP 6.3.0 e musl 1.2.4. Os códigos-fonte estão em [ipsec-dial/fontes](ipsec-dial/fontes), e os textos das licenças, em [share/doc](ipsec-dial/fontes/plugin/share/doc).

Projeto independente, sem ligação com a D-Link ou a TP-Link.
