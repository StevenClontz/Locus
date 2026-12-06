# Creates the Solid Queue tables from db/queue_schema.rb, so a plain
# `db:migrate` sets up a fresh queue database as well as `db:prepare` does.
# Its version (1) matches that schema's, so `db:prepare` (which loads the
# schema) records this migration as already run.
class CreateSolidQueueTables < ActiveRecord::Migration[8.1]
  def up
    load Rails.root.join("db/queue_schema.rb")
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
