class AddBodyToVariants < ActiveRecord::Migration[8.1]
  def change
    add_column :variants, :body, :text
  end
end
