# 📱 Gerenciador de Tarefas v2 — Flutter + SQLite + Dashboard

App de gerenciamento de tarefas com banco **SQLite local**, dashboard de produtividade com **gráficos interativos** e interface visual renovada.

---

## 🎯 Requisitos da Atividade

| Requisito | Status | Detalhes |
|---|---|---|
| Inserção de dados | ✅ | `insertTask()` em `database_helper.dart` |
| Leitura de dados | ✅ | `getAllTasks()`, `getCompletedByDay()`, `getByCategory()` |
| Banco local SQLite | ✅ | `sqflite` — arquivo `todo_app_v2.db` no dispositivo |
| Atualização | ✅ | `updateTask()`, `toggleTask()` |
| Exclusão | ✅ | `deleteTask()`, `deleteCompleted()` |
| Interface mobile | ✅ | Material 3, animações, BottomNavigationBar |

---

## 🆕 Nova Funcionalidade — Dashboard de Produtividade

A tela **Dashboard** (aba inferior) exibe:

- **Progresso geral** — barra circular + linear mostrando % de tarefas concluídas
- **Gráfico de barras** (`fl_chart`) — tarefas concluídas por dia nos últimos 7 dias, alimentado diretamente do SQLite via `GROUP BY DATE(completedAt)`
- **Distribuição por categoria** — lista com barras de progresso por categoria (Estudos, Trabalho, Pessoal…)
- **Cards de métricas** — pendentes, atrasadas, concluídas

```sql
-- Query do gráfico de barras (dashboard_screen.dart)
SELECT DATE(completedAt) as day, COUNT(*) as count
FROM tasks
WHERE isCompleted = 1 AND completedAt >= ?
GROUP BY DATE(completedAt)
ORDER BY day ASC
```

---

## 🗄️ Banco de Dados SQLite

### Tabela `tasks`

```sql
CREATE TABLE tasks (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT    NOT NULL,
  description TEXT    DEFAULT '',
  isCompleted INTEGER NOT NULL DEFAULT 0,
  priority    TEXT    NOT NULL DEFAULT 'media',
  category    TEXT    NOT NULL DEFAULT 'Geral',
  createdAt   TEXT    NOT NULL,
  dueDate     TEXT,
  completedAt TEXT        -- registra quando foi concluída (para o dashboard)
);
```

---

## 🛠️ Stack

| Pacote | Finalidade |
|---|---|
| `sqflite ^2.3.0` | Banco de dados SQLite local |
| `fl_chart ^0.68.0` | Gráfico de barras do dashboard |
| `provider ^6.1.1` | Gerenciamento de estado |
| `google_fonts ^6.1.0` | Tipografia Poppins |
| `flutter_slidable ^3.0.0` | Swipe nos cards |
| `intl ^0.18.1` | Formatação de datas em pt_BR |

---

## 📂 Estrutura

```
lib/
├── main.dart                        ← Shell com BottomNavigationBar
├── models/
│   ├── task.dart                    ← Modelo (toMap / fromMap + completedAt)
│   └── task_provider.dart           ← Estado global
├── database/
│   └── database_helper.dart         ← CRUD + queries do dashboard
├── screens/
│   ├── home_screen.dart             ← Lista, busca, filtros
│   ├── add_edit_task_screen.dart    ← Formulário validado
│   └── dashboard_screen.dart        ← 🆕 Gráficos e métricas
└── widgets/
    └── task_card.dart               ← Card com swipe actions
```

---

## ⚙️ Como Executar

```bash
git clone https://github.com/SEU_USUARIO/flutter-todo-sqlite.git
cd flutter-todo-sqlite
flutter pub get
flutter run
```

---

## 📹 Roteiro do Vídeo (≤ 6 min)

| Tempo | Conteúdo |
|---|---|
| 0:00 – 0:30 | Apresentação do app e objetivo da atividade |
| 0:30 – 1:30 | Demo: criar, editar, marcar concluída, excluir |
| 1:30 – 2:30 | `database_helper.dart`: explicar tabela e cada operação CRUD |
| 2:30 – 3:30 | Nova funcionalidade: Dashboard + mostrar queries SQL |
| 3:30 – 4:30 | `task_provider.dart`: gerenciamento de estado com Provider |
| 4:30 – 5:30 | `task.dart`: serialização `toMap` / `fromMap` |
| 5:30 – 6:00 | Conclusão e link do GitHub |
