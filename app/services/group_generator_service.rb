class GroupGeneratorService
  def initialize(category)
    @category = category
  end

  def call
    return { success: false, message: "Groups already exist" } if @category.groups.exists?
    return { success: false, message: "Not enough teams" } if @category.teams.count < 2

    ActiveRecord::Base.transaction do
      generate_groups
      distribute_teams
      generate_matches
    end

    { success: true }
  rescue StandardError => e
    { success: false, message: e.message }
  end

  private

  def generate_groups
    num_groups = @category.num_groups || calculate_num_groups
    
    ('A'..'Z').take(num_groups).each_with_index do |name, index|
      Group.create!(
        category: @category,
        name: "Group #{name}",
        position: index + 1,
        status: 'pending'
      )
    end
  end

  def calculate_num_groups
    # Default logic: aim for groups of 4
    (@category.teams.count / 4.0).ceil
  end

  def distribute_teams
    groups = @category.groups.order(:position).to_a
    teams = @category.teams.shuffle # Randomize for now, or use seeding if available

    teams.each_with_index do |team, index|
      group = groups[index % groups.size]
      
      GroupTeam.create!(
        group: group,
        team: team,
        seed: index + 1
      )
      
      # Initialize standings
      GroupStanding.create!(
        group: group,
        team: team
      )
    end
  end

  def generate_matches
    @category.groups.each do |group|
      generate_round_robin_matches(group)
    end
  end

  def generate_round_robin_matches(group)
    teams = group.teams.to_a
    # If odd number of teams, add a dummy team for bye handling logic (or just handle loops)
    # Standard Round Robin algorithm (Circle Method)
    
    return if teams.size < 2

    if teams.size.odd?
      teams << nil # Dummy team for bye
    end

    num_rounds = teams.size - 1
    half_size = teams.size / 2

    (1..num_rounds).each do |round|
      # Pair teams
      (0...half_size).each do |i|
        t1 = teams[i]
        t2 = teams[teams.size - 1 - i]

        if t1 && t2 # Neither is a bye
          GroupMatch.create!(
            group: group,
            team_1: t1,
            team_2: t2,
            status: 'scheduled',
            scheduled_at: @category.tournament.start_date # Default to start date
          )
        end
      end

      # Rotate teams (keep first fixed, rotate others)
      # [0, 1, 2, 3] -> [0, 3, 1, 2]
      teams = [teams[0]] + teams[1..-1].rotate(-1)
    end
  end
end
