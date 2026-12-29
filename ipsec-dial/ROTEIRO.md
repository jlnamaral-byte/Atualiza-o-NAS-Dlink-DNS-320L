# Discador IPsec: DNS-320L (ShareOS) para TL-ER6120

Versão 0.1.0, experimental. **Já conectou num DNS-320L e num TL-ER6120 reais**, com LAN-to-LAN, Main Mode e as propostas abaixo. As redes e os IPs deste roteiro são exemplos. A velocidade e a estabilidade por vários dias ainda não foram medidas.

## Antes
- O roteador precisa de IP público ou DDNS. Se o provedor usa CGNAT, a VPN não chega até ele.
- A rede do NAS e a do roteador precisam ser diferentes. Se as duas forem 192.168.0.x, mude uma delas.
- Faça backup da configuração do TL-ER6120.

## 1. TL-ER6120 (versões de hardware V2 e V3)
Em **VPN > IPSec > IPSec Policy > Add**:

| Campo | Valor |
|---|---|
| Mode | **LAN-to-LAN** |
| Remote Gateway | o IP público do local do NAS; se ele mudar, 0.0.0.0 |
| WAN | a porta ligada à internet |
| Local Subnet | a rede do roteador, por exemplo 192.168.50.0/24 |
| Remote Subnet | 10.77.0.0/24 |
| Pre-shared Key | aleatória, com 24 ou mais letras e números |

Em **Advanced Settings**:

| Campo | Valor |
|---|---|
| Phase-1 Proposal | sha1-aes256-dh5 |
| Exchange Mode | **Main Mode** (Modo Principal) |
| Negotiation Mode | **Responder Mode** |
| Local ID Type / Local ID | NAME / um nome para o roteador |
| Remote ID Type / Remote ID | NAME / nas |
| Phase-2 Encapsulation Mode | Tunnel Mode |
| Phase-2 Proposal | esp-sha1-aes256 |
| PFS | dh5 |

Não use Client-to-LAN: com ele, a Fase 2 foi recusada com `INVALID_ID_INFORMATION`. O Aggressive Mode também foi recusado e não é necessário.

Se essas propostas não existirem, escolha as mais fortes da lista e digite os mesmos nomes no NAS. Evite md5, des e 3des. O discador não aceita `des` nem `dh1`.

No V1 os campos ficam em telas separadas (IKE Proposal, IKE Policy, IPsec Proposal, IPsec Policy) e o tipo NAME se chama FQDN.

## 2. NAS
1. No ShareOS, entre como administrador, vá em **Apps > Store > Install package** ("Instalar pacote" em português), escolha `ipsec-dial-0.1.0.sapp` e clique em **Upload & install**. Ele aparece como "enviado – não verificado", porque não vem da loja oficial.
2. Abra **System > Terminal** e rode:

       ipsec-dial configurar
       ipsec-dial conectar

3. Em `configurar`, responda:

   | Pergunta | Resposta |
   |---|---|
   | IP publico ou DDNS do TL-ER6120 | o IP da WAN do roteador, não o do local do NAS |
   | Rede local atras do roteador | igual à Local Subnet, com a mesma máscara |
   | IP do NAS na VPN | 10.77.0.2 |
   | Local ID do roteador | igual ao Local ID do roteador |
   | Remote ID do roteador | nas |
   | Exchange Mode | **principal** (o padrão sugerido é "agressivo"; troque) |
   | Proposal da Phase-1 | sha1-aes256-dh5 |
   | Proposal da Phase-2 | esp-sha1-aes256 |
   | PFS | dh5 |

4. Se conectar, teste com `ping` no IP interno do roteador, por exemplo `ping -c 4 192.168.50.1`.
5. Só depois de funcionar, rode `ipsec-dial autoinicio ligar`.

Do lado do roteador, o NAS aparece com o IP da VPN: `\\10.77.0.2`.

## Comandos
| Comando | O que faz |
|---|---|
| `ipsec-dial estado` | mostra se está conectado |
| `ipsec-dial log` | mostra o registro |
| `ipsec-dial desconectar` | desliga a VPN |
| `ipsec-dial autoinicio desligar` | não conecta mais ao ligar o NAS |
| `ipsec-dial remover-tudo` | desliga e apaga a configuração; rode antes de desinstalar o app |

## Se não conectar
- **"sending retransmit" sem resposta no início:** o roteador não foi alcançado. Confira o IP ou DDNS e o CGNAT.
- **"NO_PROPOSAL_CHOSEN":** as propostas dos dois lados são diferentes.
- **"AUTHENTICATION_FAILED":** o Exchange Mode é diferente dos dois lados, ou o Remote ID do roteador não é igual ao do NAS.
- **"INVALID_ID_INFORMATION":** a Fase 1 passou, mas as redes não batem. Confira LAN-to-LAN, Local Subnet e Remote Subnet.
- **"message parsing failed", "malformed" ou "sending retransmit" depois de "behind NAT":** a chave pode ser diferente, ou a porta UDP 4500 está bloqueada.
- **O log para em "vici initiating":** o endereço do roteador foi digitado errado e está sendo procurado como nome.
- **Conecta, mas não há ping:** confira a Local Subnet e o firewall do roteador.

Se pedir ajuda, envie a saída de `ipsec-dial log`. Não envie a chave nem o arquivo `/etc/ipsec-dial/vpn.conf`, que a guarda em texto e só o root pode ler.

## Limites
- Uma conexão por vez, só IPv4 e chave pré-compartilhada.
- A criptografia roda no processador do NAS, sem aceleração. A velocidade no aparelho real não foi medida.
- O IKEv1, exigido pela configuração acima, está em fim de vida no strongSwan. Um roteador com WireGuard seria a solução de longo prazo.

## Origem
strongSwan 6.2.0 (com uma pequena correção, incluída no pacote), GMP 6.3.0 e musl 1.2.4. O código-fonte e o script de compilação estão na pasta [`fontes`](fontes).

Referências da TP-Link: https://www.tp-link.com/za/support/faq/2161/ e https://www.tp-link.com/ae/support/faq/2162/
