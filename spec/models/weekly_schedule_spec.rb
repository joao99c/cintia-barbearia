require "rails_helper"

RSpec.describe WeeklySchedule do
  let(:user) { users(:rui) }

  # Form params: Tuesday open with a lunch break, every other day closed.
  def params_for(tuesday)
    { "2" => tuesday }
  end

  it "reads a member's working hours into the form, with two ranges per day" do
    week = described_class.from(users(:cintia))
    tuesday = week.days.find { |day| day.wday == 2 }

    expect(tuesday.open).to be true
    expect(tuesday.shifts.size).to eq 2
    expect(week.days.find { |day| day.wday == 0 }.open).to be false
  end

  it "saves the open days' ranges, replacing the old ones" do
    week = described_class.from_params(params_for(
      open: "1", shifts: { "0" => { starts: "09:00", ends: "13:00" }, "1" => { starts: "14:00", ends: "19:00" } }
    ))

    expect(week).to be_valid
    week.save_for(user)

    expect(user.working_hours.reload.map { |hour| [ hour.wday, hour.starts_label, hour.ends_label ] })
      .to contain_exactly([ 2, "09:00", "13:00" ], [ 2, "14:00", "19:00" ])
  end

  it "requires hours on an open day" do
    week = described_class.from_params(params_for(open: "1", shifts: {}))

    expect(week).not_to be_valid
    expect(week.errors.details[:base]).to include(a_hash_including(error: :day_without_hours))
  end

  it "requires each range to end after it starts" do
    week = described_class.from_params(params_for(open: "1", shifts: { "0" => { starts: "13:00", ends: "09:00" } }))

    expect(week).not_to be_valid
    expect(week.errors.details[:base]).to include(a_hash_including(error: :day_end_before_start))
  end

  it "ignores the ranges of a closed day" do
    week = described_class.from_params(params_for(open: "0", shifts: { "0" => { starts: "13:00", ends: "09:00" } }))

    expect(week).to be_valid
    week.save_for(user)
    expect(user.working_hours.reload).to be_empty
  end
end
