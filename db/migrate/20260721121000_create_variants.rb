class CreateVariants < ActiveRecord::Migration[8.1]
  def change
    create_table :variants do |t|
      t.string :name, null: false
      t.text :description
      t.integer :price_in_minor_currency, null: false
    end
  end
end
