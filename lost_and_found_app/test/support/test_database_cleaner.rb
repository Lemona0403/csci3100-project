module TestDatabaseCleaner
  PRESERVED_TABLES = %w[ar_internal_metadata schema_migrations].freeze

  def self.clean!
    raise "Refusing to clean a non-test database." unless Rails.env.test?

    connection = ActiveRecord::Base.connection
    connection.disable_referential_integrity do
      (connection.tables - PRESERVED_TABLES).each do |table|
        connection.execute("DELETE FROM #{connection.quote_table_name(table)}")
      end
    end
  end
end
