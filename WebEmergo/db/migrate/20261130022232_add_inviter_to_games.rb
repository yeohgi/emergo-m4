class AddInviterToGames < ActiveRecord::Migration[8.1]
  def change
    add_reference :games, :inviter, null: false, foreign_key: { to_table: :users }
  end
end
