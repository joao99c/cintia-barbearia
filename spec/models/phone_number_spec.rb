require "rails_helper"

RSpec.describe PhoneNumber do
  it "assumes Portugal when there is no country code" do
    expect(described_class.normalize("912 345 678")).to eq "+351912345678"
  end

  it "keeps international numbers" do
    expect(described_class.normalize("+351 912-345-678")).to eq "+351912345678"
    expect(described_class.normalize("0034 612 345 678")).to eq "+34612345678"
  end

  it "validates the number" do
    expect(described_class.new("912345678")).to be_valid
    expect(described_class.new("123")).not_to be_valid
    expect(described_class.new("")).not_to be_valid
  end

  it "formats for display" do
    expect(described_class.new("912345678").display).to eq "+351 912 345 678"
  end
end
