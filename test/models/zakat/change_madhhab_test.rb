require "test_helper"

class Zakat::ChangeMadhhabTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    ExchangeRate.delete_all
    @start = Date.new(2024, 1, 10)
    @today = @start + 100
    zakat_metal_price(100, (@start - 1)..@today)
    @profile = zakat_profile(:hanafi)
    cash = zakat_account(Depository)
    zakat_balances(cash, { @start - 1 => 0, @start..@today => 20_000 })
    zakat_setting(cash, "cash")
    run_engine
    @running = @profile.hawls.find_by!(state: "running")
  end

  test "continue: a new row under the new madhhab keeps the running hawl's start" do
    result = change("maliki", :continue)

    assert_equal :changed, result.status
    old = @running.reload
    assert_equal [ "hanafi", "broken", @today, "madhhab_change_continue" ], [ old.madhhab, old.state, old.broken_on, old.break_reason ]
    continued = result.hawl
    assert_equal [ "maliki", @start, @start.iso8601, old.id, "running" ],
                 [ continued.madhhab, continued.started_on, continued.lot_key, continued.continued_from_id, continued.state ]
    assert_equal [ "maliki", nil, @start ], [ @profile.reload.madhhab, @profile.hanafi_nisab_metal, @profile.nisab_reached_on ]

    run_engine

    assert_equal [ [ "hanafi", @start, "broken" ], [ "maliki", @start, "running" ] ],
                 @profile.hawls.order(:madhhab).pluck(:madhhab, :started_on, :state)
    assert_equal old.id, continued.reload.continued_from_id
  end

  test "restart: a new hawl from the change date; the old row keeps its madhhab" do
    result = change("shafii", :restart)

    old = @running.reload
    assert_equal [ "hanafi", "broken", "madhhab_change_restart" ], [ old.madhhab, old.state, old.break_reason ]
    assert_equal [ "shafii", @today, @today.iso8601, nil ],
                 [ result.hawl.madhhab, result.hawl.started_on, result.hawl.lot_key, result.hawl.continued_from_id ]

    run_engine

    assert_equal [ [ "hanafi", @start, "broken" ], [ "shafii", @today, "running" ] ],
                 @profile.hawls.order(:madhhab).pluck(:madhhab, :started_on, :state)
  end

  test "a hawl that is due but not yet finalized must be settled first" do
    @running.update!(state: "due")

    assert_equal :obligation_pending, change("maliki", :continue).status
    assert_equal "hanafi", @profile.reload.madhhab
  end

  private
    def change(madhhab, mode)
      Zakat::ChangeMadhhab.call(profile: @profile, madhhab: madhhab, hanafi_nisab_metal: nil, mode: mode, on: @today)
    end

    def run_engine
      Zakat::HawlEngine.new(profile: @profile.reload, pool: zakat_pool(@profile, @start - 1, @today)).run
    end
end
