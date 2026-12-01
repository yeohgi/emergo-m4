class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.references :black, null: false, foreign_key: { to_table: :users }
      t.references :white, null: false, foreign_key: { to_table: :users }
      
      # By default a game is started as pending, since someone needs to accept it
      t.string :status, null: false, default: "pending"
      t.binary :emergo_data

      t.timestamps
    end
  end
end
