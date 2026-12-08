# Trabalho em Elixir - Desenvolvimento de um Todo List com LiveView

Aplicação web reativa de Lista de Tarefas (*Todo List*) desenvolvida em **Elixir** com **Phoenix LiveView**, persistência em **SQLite3** via **Ecto** e interface estilizada com **Tailwind CSS** e **DaisyUI**.

---

## 👥 Autores

- **Daniel Lucas Silva Aires**
- **Raphael Camara Sá**

---

## 🔗 Links do Projeto

- **Vídeo de Apresentação:** [Assistir no Google Drive](https://drive.google.com/file/d/1Oa4FWPxiCyCn2BsRXWB2DT3VLcNIMsIS/view?usp=sharing)
- **Tutorial Base:** [LambdaGeo — Tutorial de Elixir](https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/)

---

## 📝 Descrição e Funcionalidades

O projeto demonstra o desenvolvimento de uma aplicação web completa utilizando o ecossistema **Elixir/Phoenix**, onde toda a reatividade da interface acontece no servidor via WebSocket (LiveView), sem a necessidade de construir uma SPA em JavaScript separada.

### Funcionalidades implementadas
- **Criação de tarefas (`Create`):** formulário reativo com validação em tempo real (`phx-change="validate"` e `phx-submit="save_task"`), aplicando `trim`, obrigatoriedade e limite de 1 a 255 caracteres no título (`TodoList.Task.changeset/2`).
- **Listagem e estado inicial (`Read`):** carregamento das tarefas ordenadas por `id`, contador dinâmico de progresso (`concluídas/total`) e estado vazio amigável quando não há registros.
- **Conclusão de tarefas (`Update`):** alternância do status `completed` em tempo real (`phx-click="toggle_complete"`), com feedback visual (`line-through` e badge `Concluída`).
- **Exclusão de tarefas (`Delete`):** remoção definitiva do registro no banco (`phx-click="delete"`) com mensagens de feedback (*flash*) e tratamento de registros não encontrados.
- **Persistência em SQLite3:** armazenamento local no arquivo `todo_list_dev.db`, mantendo os dados salvos entre reinicializações do servidor.

---

## 🛠️ Stack Tecnológica

- **Linguagem:** [Elixir](https://elixir-lang.org/) (`~> 1.17`) sobre Erlang/OTP (BEAM)
- **Framework Web:** [Phoenix Framework](https://www.phoenixframework.org/) (`~> 1.8.17`) com servidor HTTP **Bandit**
- **Interface Reativa:** [Phoenix LiveView](https://hexdocs.pm/phoenix_live_view/) (`~> 1.2.0`)
- **Banco de Dados & ORM:** [Ecto SQL](https://hexdocs.pm/ecto_sql/) (`~> 3.12`) com SQLite3 (`ecto_sqlite3`)
- **Estilização & Ícones:** [Tailwind CSS](https://tailwindcss.com/) + [DaisyUI](https://daisyui.com/) (`v5.5.20`) + [Heroicons](https://heroicons.com/) (`v2.2.0`)

---

## 🧱 Arquitetura e Estrutura Principal

O desenvolvimento seguiu uma abordagem incremental:
1. **Setup inicial do projeto:** estrutura Phoenix, `.gitignore`, `mix.exs`, configurações por ambiente (`config/`) e componentes base (`CoreComponents`).
2. **Interface reativa em LiveView:** gerenciamento de estado, eventos e renderização com DaisyUI em `lib/todo_list_web/live/todo_live.ex`.
3. **Persistência com Ecto e SQLite3:** configuração do `TodoList.Repo` (`lib/todo_list/repo.ex`), migration da tabela `tasks` (`priv/repo/migrations/20261201162500_create_tasks.exs`) e schema/validações em `lib/todo_list/task.ex`.

Principais arquivos:
- `lib/todo_list/task.ex` — Schema Ecto (`tasks`) e `changeset/2`.
- `lib/todo_list/repo.ex` — Repositório Ecto configurado para SQLite3.
- `lib/todo_list_web/live/todo_live.ex` — LiveView principal com CRUD completo e interface DaisyUI.
- `priv/repo/migrations/20261201162500_create_tasks.exs` — Migration de criação da tabela `tasks`.
- `assets/css/app.css` — Configuração do Tailwind CSS, Heroicons e temas DaisyUI (`light` e `dark`).
- `test/todo_list/task_test.exs` e `test/todo_list_web/live/todo_live_test.exs` — Testes automatizados de unidade e LiveView.

---

## 🚀 Setup e Execução Local

### Pré-requisitos
- **Elixir** (`1.17` ou superior) e **Erlang/OTP** instalados e disponíveis no `PATH`
- **Git** (necessário para baixar dependências hospedadas no GitHub, como `heroicons` e `daisyui`)
- *(Não é necessário instalar banco de dados externo, pois o projeto utiliza SQLite3 embarcado.)*

> **Observação para Windows:** caso `elixir` ou `mix` não sejam reconhecidos após a instalação, certifique-se de que os diretórios `bin` do Erlang/OTP e do Elixir estejam no `PATH` do sistema e reabra o terminal.

### Passo a passo

1. **Clone o repositório e acesse a pasta do projeto:**
   ```bash
   git clone https://github.com/Rapha23cs/Elixir.git
   cd Elixir
   ```

2. **Garanta que o Hex e o Rebar3 estejam instalados (primeira vez no ambiente):**
   ```bash
   mix local.hex --force
   mix local.rebar --force
   ```

3. **Instale as dependências do projeto:**
   ```bash
   mix deps.get
   ```

4. **Configure o banco de dados SQLite e execute as migrations:**
   ```bash
   mix ecto.setup
   ```
   *(Opcionalmente, se for a primeira compilação dos assets frontend, execute também `mix assets.setup` e `mix assets.build`, ou rode diretamente `mix setup` que executa `deps.get`, `ecto.setup`, `assets.setup` e `assets.build` em sequência.)*

5. **Inicie o servidor Phoenix:**
   ```bash
   mix phx.server
   ```
   Ou, caso queira abrir junto o console interativo do Elixir (`IEx`):
   ```bash
   iex -S mix phx.server
   ```

6. **Acesse no navegador:**
   Abra [`http://localhost:4000`](http://localhost:4000).

---

## 🧪 Executando os Testes

Para rodar a suíte de testes automatizados (o alias cria o banco de teste, aplica as migrations e executa o `ExUnit`):
```bash
mix test
```

Para executar a verificação completa (compilação estrita com `--warnings-as-errors`, checagem de dependências, formatação e testes):
```bash
mix precommit
```
