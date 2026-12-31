# frozen_string_literal: true

class SearchFormComponent < ViewComponent::Base
  attr_reader :search

  def initialize(search:)
    super()
    @search = search
  end

  def interest_groups = { 'What would you like to do?' => 'activities', 'What would you like to eat?' => 'restaurants' }
end
