# Creates the Solid Cache tables from db/cache_schema.rb, so a plain
# `db:migrate` sets up a fresh cache database as well as `db:prepare` does.
# Its version (1) matches that schema's, so `db:prepare` (which loads the
# schema) records this migration as already run.
class CreateSolidCacheTables < ActiveRecord::Migration[8.1]
  def up
    load Rails.root.join("db/cache_schema.rb")
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
