#DO NOT CHANGE THE NUMBERS IN THE FILE NAMES
#rails likes to run the files in order of the numbers

class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :username
      t.string :password

      t.timestamps
    end
  end
end
