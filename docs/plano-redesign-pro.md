# Plano do redesign 2.0 do VetVem Pro (rascunho de 01/12/2026)

## Ponto de partida
- Pro tem ~15,8 mil linhas; `home_view.dart` sozinho tem ~4 mil (5 abas num arquivo só).
- Sem design system próprio: só `app_theme.dart`. O Tutor já tem tokens (`Vv2`), `VvSheet`, `VvPillButton`, `VvInfoCard`, `vvSnack`, `VvIcon` (Phosphor).
- Código compartilhado entre apps é por cópia (não há pacote comum).
- Cor da marca do Pro é azul; a do Tutor é laranja. Decisão de paleta é do ChatGPT/Ronald.

## Princípios (iguais ao Tutor)
- Preservar textos, estados, rotas e ações. Só visual.
- Tokens, ícones e componentes centralizados; testar a 100% e 130%; alvos de toque mínimos.
- Branch `redesign/pro-v2` a partir da main, tag `pre-redesign-pro`. Nada publicado sem homologação do Ronald.
- Ambiente de teste: emuladores com dados fictícios (hooks na branch `design-audit`).

## Fases
0. **Preparação (sem mudar telas):** copiar a base Vv2 (tokens, ícones, VvSheet, VvPillButton, VvInfoCard, vvSnack) para o Pro com paleta azul; quebrar `home_view.dart` em um arquivo por aba (refatoração pura, sem mudança visual, validada por captura antes/depois).
1. **Direção de arte:** pacote de resumo para o ChatGPT (inventário das telas do Pro + capturas da auditoria 18 imagens) e pedido de mockups 390×844, por fluxo.
2. **Piloto:** Entrar + Início (painel do dia, próximos atendimentos, avisos de pendência).
3. **Atendimento:** Agenda, detalhe do pedido, propostas de horário, prontuário, adicionais, anexos.
4. **Negócio:** Serviços (folha de serviço), Taxa de deslocamento, Financeiro (repasses, PIX), Área de atuação.
5. **Perfil e conta:** Perfil, documentos, notificações, senha, termos, VetVem Calc.
6. **Cadastro:** cadastro do profissional em passos, envio de documentos.
7. **Varredura final:** avisos rápidos, pop-ups antigos, estados vazios/erro/offline; cenários de teste.
8. **Release:** versão 2.0.0, AAB, Codemagic iOS, homologação, envio.

## Pontos de atenção
- Aba Início e detalhe do pedido concentram a regra de negócio: mexer só no visual.
- Fotos de perfil: já em 640 px (Pro 1.0.28); aviso aos profissionais para trocar a foto.
- Cuidado com o celular pessoal do Ronald nos testes (conferir app em primeiro plano).
- Versão mínima do Pro: avaliar subir só se houver mudança de dados.

## Perguntas em aberto
1. Paleta do Pro: manter o azul ou aproximar da marca (laranja)?
2. Mesma barra de navegação flutuante do Tutor?
3. Ordem: piloto por Início ou por Entrar?
