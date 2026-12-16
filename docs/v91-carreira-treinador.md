# V91 / Rev28 — Carreira do Treinador Beta
V90 liberada para continuidade, sem homologação Android. Candidata parcial, sem publicação.
- Perfil comum: Carreira exibe indicadores existentes (prestígio, diretoria, torcida, moral, recordes e títulos pessoais), vínculos identificáveis no save; preserva edição de nome, propostas, missões, histórico e sala de troféus. Gazeta usa lista compartilhada e mantém pressão, recordes e outra divisão.
- Online: Técnico, Troféus e Gazeta na navegação; perfil do treinador atual e dados do clube na temporada, sem confundir com histórico pessoal. Gazeta consulta resultados confirmados da janela já carregada, apenas temporada atual, até 30 partidas; não expõe eventos futuros nem inventa avaliações. Nenhuma consulta periódica adicional.
- Troféus Online explicita indisponibilidade de atribuição pessoal. Não premiar com base em classificação provisória. Para futura implementação, servidor deve registrar identidade estável do treinador, clube, competição, temporada, campeão e vínculo no encerramento; histórico, metas, diretoria, torcida e prestígio autoritativos. Não promover, demitir ou transferir técnicos Online sem regra validada. Não alterar contratos, saves, motor, SQL ou probabilidades nesta revisão.
- Regra V90 preservada: Online prepara antes e assiste; cálculo antecipado pelo servidor; sem intervenção manual durante transmissão.
## Checklist
- [x] Perfil e Gazeta compartilhados, atalhos Online, estados ausentes explícitos.
- [ ] Histórico pessoal, reputação, metas, diretoria, torcida, troféus e premiação oficial Online; pendências V87–V90 preservadas.
- [ ] Homologação Android, duas contas, SQL isolado, APK assinado, autorização final. Próxima V92 / Rev29: competições nacionais.
