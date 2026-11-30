class CreateGames < ActiveRecord::Migration[8.1]
  def change
    #one row per game invite / game
    create_table :games do |t|
      #the host sends the invite and plays WHITE, the guest receives it and plays BLACK
      #both point to a row in the users table
      t.references :host, null: false, foreign_key: { to_table: :users }
      t.references :guest, null: false, foreign_key: { to_table: :users }

      #invite lifecycle: "pending" (invite sent, waiting for the guest) ->
      #"active" (guest accepted -> game in progress).
      #an active game becomes "finished" when someone wins, it's a draw, or a player resigns.
      t.string :status, null: false, default: "pending"

      #WHITE_WINS, BLACK_WINS or DRAW once finished, nil while the game is still going
      t.string :result

      t.timestamps
    end
  end
end
