# Todo Day — App Flutter

Organizador de tarefas diárias com histórico completo e estatísticas acumuladas.

## Funcionalidades

### Tela 1 — Meu Dia
- Lista de tarefas do dia separadas em "Em andamento" e "Concluídas"
- Barra de progresso com percentual do dia
- Adicionar tarefa com título e categoria (Trabalho / Pessoal / Saúde)
- Marcar/desmarcar com animação
- Editar segurando a tarefa (long press)
- Deletar deslizando para a esquerda (swipe)

### Tela 2 — Estatísticas
**Aba Visão Geral:**
- Cards de resumo: total concluídas, taxa geral, sequência atual, melhor sequência
- Heatmap estilo GitHub com **todo o histórico** desde a primeira tarefa
- Barras por dia da semana acumuladas — agrupa todas as tarefas que caíram em cada dia da semana desde o início
- Filtros: 7 dias / 30 dias / Tudo

**Aba Histórico:**
- Linha do tempo completa dia a dia, agrupada por mês
- Cada dia mostra: data real, tarefas concluídas/total, taxa com badge colorido
- Badge verde (≥80%), âmbar (≥50%), vermelho (<50%)
- Dias perfeitos (100%) e difíceis (<30%) ganham label especial

### Tela 3 — Configurações
- Toggles: lembrete diário, resumo noturno, tema escuro, backup automático
- **Exportar histórico** → gera arquivo `.json` e abre compartilhamento do sistema
- **Importar histórico** → abre seletor de arquivo `.json`, faz merge inteligente (não duplica tarefas)
- Apagar todos os dados com confirmação

## Setup

```bash
# 1. Clone ou copie os arquivos do projeto
cd todo_day

# 2. Instale as dependências
flutter pub get

# 3. Rode no dispositivo/emulador
flutter run
```

## Dependências principais

| Pacote | Uso |
|---|---|
| `shared_preferences` | Persistência local das tarefas |
| `uuid` | IDs únicos para cada tarefa |
| `intl` | Formatação de datas |
| `share_plus` | Compartilhamento do arquivo JSON |
| `file_picker` | Seleção do arquivo para importação |
| `path_provider` | Diretório temporário para exportação |

## Estrutura

```
lib/
├── main.dart                  # Entry point + navegação
├── models/
│   ├── task.dart              # Model Task + categoria + serialização
│   └── settings.dart          # Model AppSettings
├── providers/
│   └── task_provider.dart     # Estado global + lógica de estatísticas
├── screens/
│   ├── today_screen.dart      # Tela principal
│   ├── stats_screen.dart      # Estatísticas + heatmap + histórico
│   └── settings_screen.dart   # Configurações + export/import
├── widgets/
│   └── common.dart            # Widgets reutilizáveis
└── utils/
    └── theme.dart             # Tema claro/escuro + cores
```

## Formato do JSON exportado

```json
[
  {
    "id": "uuid-aqui",
    "title": "Nome da tarefa",
    "isDone": true,
    "category": "work",
    "date": "2025-04-27T09:00:00.000",
    "completedAt": "2025-04-27T10:30:00.000"
  }
]
```
