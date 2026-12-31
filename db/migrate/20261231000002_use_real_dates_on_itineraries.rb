# Trip dates were stored as "mm/dd/yy" strings, which cannot be sorted, compared or validated.
class UseRealDatesOnItineraries < ActiveRecord::Migration[7.1]
  def up
    %i[start_date end_date].each do |column|
      change_column :itineraries, column, :date, using: "to_date(NULLIF(#{column}, ''), 'MM/DD/YY')"
    end
  end

  def down
    %i[start_date end_date].each do |column|
      change_column :itineraries, column, :string, using: "to_char(#{column}, 'MM/DD/YY')"
    end
  end
end
