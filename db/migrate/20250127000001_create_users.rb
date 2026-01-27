class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :uid, null: false
      t.string :provider, null: false, default: "keycloak"
      t.string :email
      t.string :name
      t.string :first_name
      t.string :last_name
      t.string :access_token
      t.string :refresh_token
      t.datetime :token_expires_at

      t.timestamps
    end

    add_index :users, [:uid, :provider], unique: true
    add_index :users, :email
  end
end
