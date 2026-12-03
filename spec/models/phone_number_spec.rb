require "rails_helper"

RSpec.describe PhoneNumber do
  it "assume Portugal quando não há indicativo" do
    expect(described_class.normalize("912 345 678")).to eq "+351912345678"
  end

  it "mantém números internacionais" do
    expect(described_class.normalize("+351 912-345-678")).to eq "+351912345678"
    expect(described_class.normalize("0034 612 345 678")).to eq "+34612345678"
  end

  it "valida o número" do
    expect(described_class.new("912345678")).to be_valid
    expect(described_class.new("123")).not_to be_valid
    expect(described_class.new("")).not_to be_valid
  end

  it "formata para mostrar" do
    expect(described_class.new("912345678").display).to eq "+351 912 345 678"
  end
end
