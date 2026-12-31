# frozen_string_literal: true

class PackingItemsController < ApplicationController
  include TripScoped

  def create
    contents = params[:suggest] ? PackingItem.suggestions_for(@itinerary) : [params.dig(:packing_item, :content)]
    PackingItem.transaction { contents.each { |content| @itinerary.packing_items.create(content:) } }
    return_to_trip
  end

  def update
    item.update!(params.require(:packing_item).permit(:packed))
    return_to_trip
  end

  def destroy
    item.destroy!
    return_to_trip
  end

  private

  def item = @itinerary.packing_items.find(params[:id])
end
