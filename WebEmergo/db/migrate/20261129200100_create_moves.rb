class CreateMoves < ActiveRecord::Migration[8.1]
  def change
    #one row per accepted move
    create_table :moves do |t|
      t.references :game, null: false, foreign_key: true
      t.integer :seq, null: false

      # place, move or capture
      t.string :kind, null: false
      # WHITE or BLACK
      t.string :color, null: false

      # from: the moving stack / capturer (nil for place)
      t.integer :from_row
      t.integer :from_col
      # to: the placement cell / destination / captured stack
      t.integer :to_row, null: false
      t.integer :to_col, null: false

      t.timestamps
    end

    add_index :moves, [ :game_id, :seq ], unique: true
  end
end
