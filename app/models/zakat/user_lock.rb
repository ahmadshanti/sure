# Runs one user's zakat work at a time, across processes. The hawl engine and
# the ledger commands write the user's hawls and ledger rows under unique
# keys, so two runs at once would race; a second run waits for the first.
# A session-level PostgreSQL advisory lock, released when the block ends.
module Zakat::UserLock
  def self.with(user_id)
    key = Digest::MD5.hexdigest("zakat:#{user_id}").to_i(16) % (2**62)
    connection = ActiveRecord::Base.connection
    connection.execute(ActiveRecord::Base.sanitize_sql_array([ "SELECT pg_advisory_lock(?)", key ]))
    begin
      yield
    ensure
      connection.execute(ActiveRecord::Base.sanitize_sql_array([ "SELECT pg_advisory_unlock(?)", key ]))
    end
  end
end
