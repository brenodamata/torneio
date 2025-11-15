# Clear existing data
puts "Cleaning database..."
Tournament.destroy_all

# Create Tournament
puts "Creating tournament..."
tournament = Tournament.create!(
  name: "Torneio de Futevolei 2025",
  description: "Torneio anual de futevolei com múltiplas categorias",
  start_date: Date.today + 30.days,
  end_date: Date.today + 31.days,
  num_courts: 4,
  location: "Praia de Copacabana - Rio de Janeiro",
  status: "draft"
)

# Create Courts
puts "Creating courts..."
4.times do |i|
  tournament.courts.create!(
    name: "Quadra #{i + 1}",
    location: "Setor #{('A'..'D').to_a[i]}",
    active: true,
    display_order: i + 1
  )
end

# Create Players
puts "Creating players..."
players = []
player_names = [
  "André Silva", "Bruno Costa", "Carlos Santos", "Daniel Oliveira",
  "Eduardo Souza", "Felipe Lima", "Gabriel Alves", "Henrique Rocha",
  "Igor Fernandes", "João Martins", "Lucas Pereira", "Marcos Ribeiro",
  "Nicolas Carvalho", "Otávio Dias", "Pedro Gomes", "Rafael Barbosa",
  "Sérgio Araújo", "Thiago Monteiro", "Vinícius Correia", "Wagner Teixeira",
  "Alexandre Nunes", "Bernardo Castro", "Caio Lopes", "Diego Moreira",
  "Emerson Reis", "Fábio Cardoso", "Guilherme Freitas", "Heitor Pinto",
  "Ítalo Mendes", "Jeferson Ramos", "Kevin Duarte", "Leandro Barros",
  "Murilo Campos", "Nathan Azevedo", "Oscar Vieira", "Paulo Nascimento",
  "Rodrigo Cunha", "Samuel Farias", "Túlio Moura", "Ulisses Batista",
  "Vagner Melo", "William Soares", "Xavier Nogueira", "Yuri Pacheco",
  "Zé Carlos", "Alberto Macedo", "Bento Lacerda", "Cláudio Xavier"
]

player_names.each do |name|
  players << tournament.players.create!(
    name: name,
    email: "#{name.downcase.gsub(' ', '.')}@example.com"
  )
end

puts "Created #{players.count} players"

# Create Teams for Master category (12 teams)
puts "Creating teams for Master category..."
master_teams = []
12.times do |i|
  team = tournament.teams.create!(
    name: "Dupla Master #{i + 1}",
    status: "active"
  )

  # Assign 2 players to each team
  left_player = players[i * 2]
  right_player = players[i * 2 + 1]

  team.team_players.create!(player: left_player, position: "left")
  team.team_players.create!(player: right_player, position: "right")

  master_teams << team
end

# Create Teams for Iniciantes category (12 teams)
puts "Creating teams for Iniciantes category..."
iniciantes_teams = []
12.times do |i|
  team = tournament.teams.create!(
    name: "Dupla Iniciantes #{i + 1}",
    status: "active"
  )

  # Assign 2 players (continuing from where master left off)
  left_player = players[24 + i * 2]
  right_player = players[24 + i * 2 + 1]

  team.team_players.create!(player: left_player, position: "left")
  team.team_players.create!(player: right_player, position: "right")

  iniciantes_teams << team
end

puts "Created #{master_teams.count + iniciantes_teams.count} teams"

# Create Categories
puts "Creating categories..."

# Day 1 Categories
master = tournament.categories.create!(
  name: "Master",
  day_number: 1,
  num_teams: 12,
  format_type: "groups_knockout",
  display_order: 1,
  status: "draft",
  num_groups: 4,
  group_size: 3,
  repechage_enabled: true,
  knockout_type: "single_elim",
  third_place_match: true,
  advancement_rules: {
    "group_winners" => "direct_to_quarters",
    "second_place" => "repechage",
    "third_place" => "repechage"
  },
  tiebreak_rules: {
    "criteria" => ["points", "head_to_head", "points_diff"]
  }
)

iniciantes = tournament.categories.create!(
  name: "Iniciantes",
  day_number: 1,
  num_teams: 12,
  format_type: "groups_knockout",
  display_order: 2,
  status: "draft",
  num_groups: 4,
  group_size: 3,
  repechage_enabled: true,
  knockout_type: "single_elim",
  third_place_match: true,
  advancement_rules: {
    "group_winners" => "direct_to_quarters",
    "second_place" => "repechage",
    "third_place" => "repechage"
  },
  tiebreak_rules: {
    "criteria" => ["points", "head_to_head", "points_diff"]
  }
)

# Day 2 Categories
category_a = tournament.categories.create!(
  name: "A",
  day_number: 2,
  num_teams: 12,
  format_type: "groups_knockout",
  display_order: 3,
  status: "draft",
  num_groups: 4,
  group_size: 3,
  repechage_enabled: true,
  knockout_type: "single_elim",
  third_place_match: true,
  advancement_rules: {
    "group_winners" => "direct_to_quarters",
    "second_place" => "repechage",
    "third_place" => "repechage"
  },
  tiebreak_rules: {
    "criteria" => ["points", "head_to_head", "points_diff"]
  }
)

category_b = tournament.categories.create!(
  name: "B",
  day_number: 2,
  num_teams: 12,
  format_type: "groups_knockout",
  display_order: 4,
  status: "draft",
  num_groups: 4,
  group_size: 3,
  repechage_enabled: true,
  knockout_type: "single_elim",
  third_place_match: true,
  advancement_rules: {
    "group_winners" => "direct_to_quarters",
    "second_place" => "repechage",
    "third_place" => "repechage"
  },
  tiebreak_rules: {
    "criteria" => ["points", "head_to_head", "points_diff"]
  }
)

category_c = tournament.categories.create!(
  name: "C",
  day_number: 2,
  num_teams: 12,
  format_type: "groups_knockout",
  display_order: 5,
  status: "draft",
  num_groups: 4,
  group_size: 3,
  repechage_enabled: true,
  knockout_type: "single_elim",
  third_place_match: true,
  advancement_rules: {
    "group_winners" => "direct_to_quarters",
    "second_place" => "repechage",
    "third_place" => "repechage"
  },
  tiebreak_rules: {
    "criteria" => ["points", "head_to_head", "points_diff"]
  }
)

misto = tournament.categories.create!(
  name: "Misto",
  day_number: 2,
  num_teams: 12,
  format_type: "mixed_split_AB",
  display_order: 6,
  status: "draft",
  num_groups: 4,
  group_size: 3,
  repechage_enabled: true,
  knockout_type: "single_elim",
  third_place_match: true,
  advancement_rules: {
    "category_a" => {
      "all_first_place" => true,
      "best_second_place_count" => 2,
      "criteria" => ["points", "head_to_head", "points_diff"]
    },
    "category_b" => {
      "worst_second_place_count" => 2,
      "all_third_place" => true
    }
  },
  tiebreak_rules: {
    "criteria" => ["head_to_head", "points_diff"]
  },
  special_logic: {
    "split_after_groups" => true,
    "separate_finals" => true
  },
  schedule_notes: "Split into A and B after group stage"
)

pro = tournament.categories.create!(
  name: "Pro",
  day_number: 2,
  num_teams: 8,
  format_type: "double_elim",
  display_order: 7,
  status: "draft",
  num_groups: 0,
  group_size: 0,
  repechage_enabled: false,
  knockout_type: "double_elim",
  third_place_match: true,
  advancement_rules: {
    "format" => "double_elimination",
    "total_matches" => 14
  },
  tiebreak_rules: {},
  schedule_notes: "Double elimination - 14 matches total"
)

# Register teams to categories
puts "Registering teams to categories..."
master_teams.each do |team|
  master.team_category_registrations.create!(team: team, status: "confirmed", registered_at: Time.now)
end

iniciantes_teams.each do |team|
  iniciantes.team_category_registrations.create!(team: team, status: "confirmed", registered_at: Time.now)
end

puts "\n" + "="*60
puts "SEED DATA CREATED SUCCESSFULLY!"
puts "="*60
puts "Tournament: #{tournament.name}"
puts "  Location: #{tournament.location}"
puts "  Dates: #{tournament.start_date.strftime('%d/%m/%Y')} - #{tournament.end_date.strftime('%d/%m/%Y')}"
puts "  Courts: #{tournament.courts.count}"
puts "\nPlayers: #{tournament.players.count}"
puts "Teams: #{tournament.teams.count}"
puts "\nCategories:"
tournament.categories.order(:display_order).each do |cat|
  puts "  - #{cat.name} (Day #{cat.day_number}): #{cat.teams.count} teams registered"
end
puts "="*60
puts "\nYou can now start the server with: bin/rails server"
puts "Visit: http://localhost:3000"
puts "="*60
