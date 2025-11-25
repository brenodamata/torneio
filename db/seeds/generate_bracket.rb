# Find a category with at least 4 teams
category = Category.joins(:teams).group('categories.id').having('count(teams.id) >= 4').first

unless category
  puts "No category with at least 4 teams found. Please create one first."
  exit
end

puts "Generating bracket for category: #{category.name}"

# Create Bracket
bracket = Bracket.create!(
  category: category,
  bracket_type: 'single_elim',
  status: 'pending'
)

teams = category.teams.limit(4).to_a
t1, t2, t3, t4 = teams

# Create Final Match (Match 3)
final = BracketMatch.create!(
  bracket: bracket,
  round_number: 2,
  match_number: 1,
  status: 'pending',
  round_name: 'Final'
)

# Create Semi-Finals (Match 1 & 2)
semi1 = BracketMatch.create!(
  bracket: bracket,
  round_number: 1,
  match_number: 1,
  status: 'pending',
  team_1: t1,
  team_2: t2,
  winner_next_match: final,
  round_name: 'Semi-Final'
)

semi2 = BracketMatch.create!(
  bracket: bracket,
  round_number: 1,
  match_number: 2,
  status: 'pending',
  team_1: t3,
  team_2: t4,
  winner_next_match: final,
  round_name: 'Semi-Final'
)

puts "Bracket generated successfully!"
puts "Bracket ID: #{bracket.id}"
puts "Matches created: #{bracket.bracket_matches.count}"
