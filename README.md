<div align="center">

# 💳 Sistema de Análise e Liberação de Crédito

**Do papel ao sistema: solicitação, análise, aprovação e histórico de crédito de clientes, 100% dentro do Sankhya ERP.**

<img width="1902" height="909" alt="image" src="https://github.com/user-attachments/assets/98be29df-3ed7-4d7d-a00b-0ebce89ea1b1" />
<img width="1882" height="885" alt="image" src="https://github.com/user-attachments/assets/9876b51d-b022-4067-8530-e26e379dcbd2" />
<img width="1884" height="882" alt="image" src="https://github.com/user-attachments/assets/fdcd89cc-9002-4cd8-bfaa-b6695c19618a" />
<img width="1351" height="888" alt="image" src="https://github.com/user-attachments/assets/504725af-6dea-4c41-89ba-61b7fd9922b9" />

</div>

---

## 📌 Visão geral

Este projeto digitaliza todo o ciclo de **análise de crédito e cadastro de clientes**, envolvendo **três áreas**: o **comercial** (vendedores), o **financeiro** e a **diretoria**.

Tudo foi construído como extensão do **Sankhya ERP**, usando dashboards HTML5/JSP, tabelas customizadas, procedures e triggers em Oracle PL/SQL, e um processo do **Sankhya Flow** que acompanha a tarefa de ponta a ponta.

---

## 🔄 Antes × Depois

| | ❌ Antes | ✅ Agora |
|---|---|---|
| **Solicitação do vendedor** | Pedido informal, sem padrão e difícil de acompanhar | Solicitação padronizada na tela, com tipo de serviço, anexos e acompanhamento de status |
| **Análise do financeiro** | Análise manual, resultado em planilhas e papéis | Tela de análise com limite, parecer, decisão, anexos e histórico gravados no sistema |
| **Aprovação da diretoria** | O financeiro **imprimia a papelada** e levava para a diretoria assinar | A diretoria avalia direto na tela, com todos os dados e anexos, sem papel |
| **Histórico** | Espalhado em papéis, e-mails e conversas | Linha do tempo completa por cliente: quem fez, quando, o que decidiu e por quê |
| **Comunicação** | Cobrança por mensagem e telefone | Mensagens dentro da solicitação e e-mails automáticos a cada etapa |
| **Controle do limite** | Difícil saber quanto cada cliente já consumiu | Tela de limite consumido com visão por cliente e pendências |
| **Rastreabilidade** | Baixa, dependia de memória e de arquivos soltos | Auditoria total: cada ação fica registrada com usuário, data e decisão |

---

## 🧩 Módulos

### 1. 📝 Solicitação de Análise / Cadastro  _(Comercial)_

Tela usada pelo vendedor para abrir e acompanhar pedidos ao financeiro.

- Abertura de solicitação por **tipo de serviço**: Cadastro, Análise de crédito, Inclusão ao grupo de parceiro e Reanálise de cadastro.
- **Regras e checklist por tipo**, indicando os documentos e dados exigidos.
- **Anexos** (documentos do cliente) vinculados à solicitação.
- **Mensagens** entre vendedor e financeiro dentro da própria solicitação, mesmo com ela em andamento.
- **Acompanhamento de status**: Aberto, Em andamento, Pendente e Finalizado.
- Cada vendedor vê **apenas as suas solicitações**; perfis do financeiro e da gestão enxergam todas.
- **Tela "Meus parceiros"**: o vendedor consulta o limite de crédito dos próprios clientes sem depender do financeiro.

### 2. 💼 Análise de Crédito – Financeiro

Painel de trabalho do financeiro, com todas as pendências em um só lugar.

- Lista de **solicitações dos vendedores** e **eventos de liberação de crédito** pendentes.
- Formulário de análise com **limite atual × novo limite**, parecer, forma de pagamento e anexos.
- Aba de **Pagamentos** do cliente para embasar a decisão.
- **Decisão**: Aprovado, Reprovado ou **Encaminhado** (envia para a diretoria avaliar).
- **Resposta direta ao vendedor** e finalização da solicitação na mesma tela.
- **Histórico completo** do cliente: todas as análises anteriores, com autor, data e decisão.
- **Travas de segurança do processo**:
  - Depois que a diretoria devolve Aprovado/Reprovado, o financeiro não consegue reenviar à diretoria sem mudar a decisão para _Encaminhado_ de forma consciente.
  - Ao concluir uma análise com Aprovado/Reprovado, o sistema exige **resposta ao vendedor** e a solicitação marcada como **Finalizada**, evitando demandas "esquecidas" abertas no painel.

### 3. 🏛️ Análise de Crédito – Diretoria

Painel exclusivo da diretoria.

- Exibe somente o que foi **encaminhado pelo financeiro**.
- Mostra o **parecer do financeiro**, o limite sugerido, histórico e anexos.
- Decisão de **Aprovar**, **Reprovar** ou **Devolver ao financeiro**, com justificativa.
- Ao decidir, o resultado volta automaticamente para o financeiro e, se aplicável, **o evento de crédito é liberado**.
- Fim da papelada impressa: a assinatura virou **registro digital com data, usuário e decisão**.

### 4. 📊 Limite de Crédito Consumido

Visão gerencial do uso do limite de cada cliente.

- Limite concedido × consumido × disponível.
- Aba **"Solicitações do financeiro (pendentes)"** com análises que ainda precisam ser enviadas à diretoria.
- Ação de **descartar pendências** obsoletas, com registro no histórico.
- **Acesso restrito por grupo de usuários**: apenas perfis autorizados do financeiro e da gestão.

### 5. 🏠 Cards na tela inicial

- Cards com a **quantidade de pendências** para o financeiro e para a diretoria, direto na home do Sankhya.
- Atalho que abre o painel correspondente.

---

## ⚙️ Automações

### 📧 E-mails automáticos

Procedure Oracle (`AD_ENVIAR_EMAIL_CREDITO`) com triggers que disparam e-mails nos momentos certos:

| Evento | Quem recebe |
|---|---|
| Nova solicitação de vendedor | Financeiro |
| Novo evento de liberação de crédito | Financeiro |
| Nova mensagem na solicitação | Parte envolvida |
| Análise encaminhada | Diretoria |

- Destinatários definidos por **flag no cadastro de usuário** (sem alterar código para incluir ou remover alguém).
- Envio com **pequeno atraso programado** para evitar e-mail de evento liberado em seguida.

### 🔁 Integração com o Sankhya Flow

Processo **"Análise e Liberação de Crédito"** que cria a tarefa para o financeiro, acompanha a decisão e trata o laço de **Encaminhado** para a diretoria (gateway + tarefa de serviço que verifica a decisão).

### 🧹 Limpeza automática de tarefas órfãs

Uma **Ação Agendada** executa a procedure `AD_CANCELA_FLOW_ORFAS` várias vezes ao dia e **cancela tarefas do Flow** cujo evento já foi liberado, foi removido ou cuja solicitação já foi finalizada. Tudo é gravado em tabela de log (`AD_FLOWCANCELLOG`) para auditoria.

---

## 🔐 Segurança e governança

- **Controle de acesso por grupo** (`TSIUSU.CODGRUPO`) em cada tela.
- **Segregação de funções**: vendedor solicita, financeiro analisa, diretoria aprova.
- **Auditoria completa** na tabela `AD_ANALISECRED`: usuário, data, ação, decisão, limite anterior e novo limite, parecer.
- Ações registradas: salvou, enviou à diretoria, devolveu ao financeiro, liberou evento, pendência descartada.
- Mensagens de bloqueio claras quando o perfil não tem permissão.

---

## 📈 Benefícios para o negócio

### Financeiro
- ✅ **Fim da papelada**: nada precisa ser impresso, levado ou arquivado fisicamente.
- ✅ **Tudo em um só lugar**: pendências, histórico, anexos e decisões no mesmo painel.
- ✅ **Menos retrabalho**: travas evitam enviar à diretoria algo já decidido ou esquecer de responder o vendedor.
- ✅ **Visão do limite consumido** de cada cliente para decidir com mais segurança.
- ✅ **Pendências sempre limpas**: automações removem tarefas órfãs e pendências obsoletas.

### Comercial
- ✅ **Transparência**: o vendedor acompanha o andamento sem precisar cobrar.
- ✅ **Comunicação direta** com o financeiro dentro da solicitação.
- ✅ **Autonomia**: consulta o limite dos próprios clientes na tela "Meus parceiros".
- ✅ **Resposta mais rápida**, com notificações e status claros.

### Diretoria
- ✅ **Decisão com contexto**: parecer, histórico e anexos na mesma tela.
- ✅ **Aprovação em qualquer lugar**, sem depender de documento físico.
- ✅ **Registro confiável** para auditorias e consultas futuras.

### Empresa
- ⏱️ **Redução do tempo** entre solicitação e liberação.
- 🔍 **Rastreabilidade total** do histórico de crédito.
- 🛡️ **Menos risco** de decisões sem registro ou sem alçada.
- 🌱 **Processo padronizado** e escalável.

---

## 🔁 Fluxo resumido

```
 VENDEDOR                FINANCEIRO                  DIRETORIA
    │                        │                           │
    │ 1. Abre solicitação    │                           │
    ├───────────────────────▶│                           │
    │   (anexos, mensagens)  │ 2. Analisa limite,        │
    │                        │    pagamentos, histórico  │
    │                        │                           │
    │                        │ 3. Decide:                │
    │                        │   • Aprova / Reprova ─────┼─▶ (finaliza e responde)
    │                        │   • Encaminha ───────────▶│ 4. Avalia e decide
    │                        │◀──────────────────────────┤    (aprova / reprova / devolve)
    │ 5. Recebe resposta     │ 6. Responde o vendedor    │
    │◀───────────────────────┤    e finaliza             │
    │                        │                           │
    └──────── Tudo registrado no histórico e com e-mails automáticos ────────┘
```

---

## 🗂️ Estrutura do repositório

```
.
├── docs/
│   └── img/                                   # prints das telas
├── jsp/
│   ├── solicitacao_analise_cadastro.jsp       # Solicitação do vendedor
│   ├── limite_credito_meus_parceiros.jsp      # Limite dos clientes do vendedor
│   ├── analise_credito_pendentes.jsp          # Análise do financeiro
│   ├── analise_credito_diretoria.jsp          # Análise da diretoria
│   ├── limite_credito_consumido.jsp           # Limite consumido
│   ├── card_pendentes_credito.jsp             # Card da home (financeiro)
│   ├── card_pendentes_credito_diretoria.jsp   # Card da home (diretoria)
│   └── flow_cancelar_tarefas_orfas.jsp        # Utilitário de cancelamento manual
├── sql/
│   ├── 09_email_atraso.sql                    # Envio de e-mail com atraso
│   ├── 10_email_credito.sql                   # Procedure principal de e-mails
│   ├── 14_proc_cancela_flow_orfas.sql         # Limpeza de tarefas órfãs + log
│   └── 15_log_diagnostico_email_credito.sql   # Log de diagnóstico de e-mails
├── flow/
│   └── 13_script_verifica_encaminhado.js      # Script da tarefa de serviço do Flow
└── README.md
```

> Ajuste os nomes das pastas conforme a organização final do seu repositório.

---

## 🛠️ Tecnologias

- **Sankhya ERP** (dashboards, Ações Agendadas, Flow, Liberação de Limites)
- **Oracle Database**: PL/SQL, procedures, triggers, `DBMS_JOB`
- **JSP + HTML5 + CSS3 + JavaScript** (sem dependências externas)
- **Sankhya Flow**: processo e tarefa de serviço em script
- **Serviços do Sankhya** (`DatasetSP`, `AcompanhamentoSolicitacoesSP`) para gravação e consulta

---

## 🚀 Instalação (resumo)

1. **Banco de dados**: executar os scripts SQL em ordem, criando tabelas, procedures e triggers.
2. **Cadastro de usuários**: marcar nos usuários os flags de recebimento de e-mail (financeiro e diretoria).
3. **Dashboards**: importar os arquivos JSP como componentes HTML5 no Sankhya e configurar os grupos com acesso.
4. **Cards**: adicionar os cards de pendências à tela inicial.
5. **Flow**: publicar o processo "Análise e Liberação de Crédito" e cadastrar o script da tarefa de serviço.
6. **Ação Agendada**: criar a ação do tipo _Procedimento de banco de dados_ para `AD_CANCELA_FLOW_ORFAS`, várias vezes ao dia.

---

## 👤 Autor

**Jesiel** — Desenvolvedor na Tradipar
Soluções e integrações para o Sankhya ERP.

---

<div align="center">

_Menos papel, mais controle, decisões mais rápidas e histórico confiável._

</div>
