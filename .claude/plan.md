### 1. **ARQUITETURA DO SISTEMA**

#### 1.1 Estrutura de Dados Principal

```
- Torneio
  ├── Configurações Gerais
  ├── Categorias (Master, Iniciantes, A, B, C, Misto, Pro)
  ├── Duplas/Jogadores
  ├── Grupos
  ├── Partidas
  ├── Chaveamentos
  └── Quadras/Horários
```

#### 1.2 Componentes do Sistema

1. **Gerenciador de Categorias** - Configuração e regras específicas
2. **Gerenciador de Duplas** - Registro e validação de jogadores
3. **Gerenciador de Grupos** - Sorteio e tabelas da fase de grupos
4. **Gerenciador de Mata-Mata** - Chaveamentos e progressão
5. **Gerenciador de Partidas** - Resultados e atualizações
6. **Controlador de Quadras** - Agendamento e disponibilidade
7. **Sistema Anti Double-Booking** - Validação de conflitos

### 2. **MODELOS DE DADOS**

#### 2.1 Entidades Principais

- **Jogador**: ID, nome, nivel (0-5), categorias participantes
- **Dupla**: ID, jogador1, jogador2, categoria
- **Categoria**: ID, tipo, formato, número de duplas, regras
- **Grupo**: categoria, duplas, classificação
- **Partida**: dupla1, dupla2, placar, fase, quadra, horário
- **Chaveamento**: categoria, fase, partidas, progressão

Todo o codigo sera feito em ingles. Vamos detalhar mais afundo as entidades principais:
##### Jogador - `players`
[Inference] Cadastro de jogadores com nível.
- `id` **pk**
- `name`
- `level` (int 0 - 5)
    - 0 iniciante
    - 1 bronze
    - 2 prata
    - 3 ouro
    - 4 pro_usa
    - 5 pro_br

##### Categoria - `categories`
[Inference] Cada categoria no torneio.
- `id`
- `name`
    - Exemplos: `"Master"`, `"Iniciantes"`, `"A"`, `"B"`, `"C"`, `"Misto"`, `"Pro"`
- `day_number` (1 ou 2)
- `num_teams (8, 12, etc.)
- `format_type`
    - Exemplos de valores:
        - `"groups_knockout"` para Master, Iniciantes, A, B, C
        - `"mixed_split_AB"` para Misto
        - `"double_elim"` para Pro

##### Dupla - `teams`
[Inference] Cada dupla inscrita em uma categoria.
- `id` **pk**
- `category_id` → FK `categories`
- `left_player_id` → FK `players`
- `right_player_id` → FK `players`
- `name` ou `code` (ex.: “Master 01”, “Time 3”) (optional)


##### Partida - `matches`
[Inference] Cada partida disputada no torneio.
- `id` **pk**
- `category_id` → FK `categories`
- `home_team_id` → FK `teams`
- `away_team_id` → FK `teams`
- `home_score` - *int*
- `away_score` - *int*



#### 2.2 Regras de Negócio

- Validação de jogador único por horário
- Cálculo automático de classificação
- Progressão automática entre fases
- Critérios de desempate configuráveis

### 3. **FUNCIONALIDADES PRINCIPAIS**

#### 3.1 Cadastro e Inscrições

- [ ]  Cadastrar jogadores
- [ ]  Formar duplas
- [ ]  Inscrever duplas nas categorias
- [ ]  Validar double-booking

#### 3.2 Fase de Grupos

- [ ]  Sortear grupos automaticamente
- [ ]  Gerar tabela de jogos
- [ ]  Registrar resultados
- [ ]  Atualizar Tabela de Classificacao do grupo
- [ ]  Calcular classificação
- [ ]  Aplicar critérios de desempate

#### 3.3 Fase Mata-Mata

- [ ]  Gerar chaveamento baseado na classificação
- [ ]  Criar repescagens conforme formato
- [ ]  Atualizar bracket automaticamente
- [ ]  Determinar campeões

#### 3.4 Categoria Misto (Especial)

- [ ]  Dividir em A e B após grupos
- [ ]  Gerar novos chaveamentos
- [ ]  Gerenciar duas sub-categorias

#### 3.5 Categoria Pro (Dupla Eliminação)

- [ ]  Chave principal (winners)
- [ ]  Chave de repescagem (losers)
- [ ]  Grande final

### 4. **INTERFACE DO USUÁRIO**

#### 4.1 Visualizações

- Dashboard geral do torneio
- Tabelas de grupos interativas
- Brackets de mata-mata visuais
- Calendário de jogos por quadra
- Resultados em tempo real

#### 4.2 Funcionalidades Admin

- Adicionar/editar duplas
- Lançar resultados
- Gerar próxima rodada
- Resolver conflitos
- Exportar resultados

### 5. **IMPLEMENTAÇÃO TÉCNICA**

#### 5.1 Tecnologias Sugeridas

- **Frontend**: Rails com Hotwire e Tailwind? (ou qualquer outro sugerido por Rails)
- **Backend**: Ruby on Rails
- **Banco de Dados**: PostgreSQL/MongoDB
- **Real-time**: WebSockets (ActionCable) para atualizações ao vivo

#### 5.2 Algoritmos Principais

1. **Sorteio de Grupos**: Distribuição balanceada
2. **Cálculo de Classificação**: Pontos, saldo, confronto direto
3. **Geração de Chaveamento**: Baseado em posições finais
4. **Detecção de Conflitos**: Verificação de jogadores em múltiplas partidas

### 6. **FLUXO DE TRABALHO DO TORNEIO**

```
1. PRÉ-TORNEIO
   ├── Cadastrar jogadores
   ├── Formar duplas
   └── Inscrever nas categorias

2. DIA 1
   ├── Master
   │   ├── Fase de grupos (12 jogos)
   │   ├── Repescagem (4 jogos)
   │   ├── Quartas (4 jogos)
   │   ├── Semis (2 jogos)
   │   └── Final (1 jogo)
   └── Iniciantes (mesmo formato)

3. DIA 2
   ├── Categorias A, B, C (mesmo formato do Dia 1)
   ├── Misto
   │   ├── Fase de grupos
   │   ├── Divisão A/B
   │   └── Mata-mata separado
   └── Pro (dupla eliminação - 14 jogos)

4. PÓS-TORNEIO
   └── Relatórios e premiação
```

### 7. **PRÓXIMOS PASSOS**

1. **Fase 1**: Criar estrutura básica de dados e modelos
2. **Fase 2**: Implementar lógica de grupos e classificação
3. **Fase 3**: Desenvolver sistema de mata-mata
4. **Fase 4**: Adicionar formatos especiais (Misto e Pro)
5. **Fase 5**: Interface visual e testes
6. **Fase 6**: Sistema de relatórios e exportação

