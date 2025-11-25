class CategoriesController < ApplicationController
  before_action :set_tournament, only: [:index, :new, :create]
  before_action :set_category, only: [:show, :edit, :update, :destroy, :advance_phase]

  def index
    @categories = @tournament.categories.order(:display_order, :name)
  end

  def show
    @groups = @category.groups.includes(:teams)
    @brackets = @category.brackets
  end

  def new
    @category = @tournament.categories.new
  end

  def create
    @category = @tournament.categories.new(category_params)

    if @category.save
      redirect_to category_path(@category), notice: "Category was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      redirect_to category_path(@category), notice: "Category was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @category.destroy
    redirect_to tournament_categories_url(@tournament), notice: "Category was successfully deleted."
  end

  def advance_phase
    if @category.can_advance?
      previous_phase = @category.phase_name

      if @category.advance_phase!
        new_phase = @category.phase_name
        redirect_to category_path(@category),
                    notice: "Category advanced from #{previous_phase} to #{new_phase}."
      else
        redirect_to category_path(@category),
                    alert: "Failed to advance category phase. Please try again."
      end
    else
      redirect_to category_path(@category),
                  alert: "Cannot advance phase: #{@category.next_action_message}"
    end
  end

  private

  def set_tournament
    @tournament = Tournament.find(params[:tournament_id])
  end

  def set_category
    @category = Category.find(params[:id])
    @tournament = @category.tournament
  end

  def category_params
    params.require(:category).permit(
      :name, :day_number, :num_teams, :format_type, :display_order, :status,
      :num_groups, :group_size, :repechage_enabled, :knockout_type, :third_place_match,
      :advancement_rules, :tiebreak_rules, :special_logic, :schedule_notes
    )
  end
end
