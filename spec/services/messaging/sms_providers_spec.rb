require "rails_helper"

RSpec.describe Messaging::SmsProviders do
  it "builds the provider named in SMS_PROVIDER" do
    expect(described_class.build).to be_a(Messaging::SmsProviders::Test)
    expect(described_class.build("log")).to be_a(Messaging::SmsProviders::Log)
  end

  it "refuses an unknown provider" do
    expect { described_class.build("carrier-pigeon") }.to raise_error(ArgumentError, /carrier-pigeon/)
  end

  it "refuses an invalid number before sending" do
    expect { described_class.build.deliver(to: "123", body: "Hi") }
      .to raise_error(Messaging::SmsProviders::DeliveryError)
    expect(sent_sms).to be_empty
  end

  it "cuts messages that are too long" do
    described_class.build.deliver(to: "+351912000001", body: "a" * 500)

    expect(sent_sms.last[:body].length).to eq Messaging::SmsProviders::Base::MAX_LENGTH
  end

  describe Messaging::SmsProviders::Log do
    it "writes the message to the log instead of sending it" do
      allow(Rails.logger).to receive(:info)

      described_class.new.deliver(to: "+351912000001", body: "Code 123456")

      expect(Rails.logger).to have_received(:info).with(/Code 123456/)
    end
  end

  describe Messaging::SmsProviders::Twilio do
    let(:url) { "https://api.twilio.com/2010-04-01/Accounts/AC123/Messages.json" }

    around do |example|
      keys = %w[TWILIO_ACCOUNT_SID TWILIO_AUTH_TOKEN TWILIO_FROM]
      original = ENV.to_h.slice(*keys)
      ENV.update("TWILIO_ACCOUNT_SID" => "AC123", "TWILIO_AUTH_TOKEN" => "secret", "TWILIO_FROM" => "Barbershop")
      example.run
    ensure
      keys.each { |key| ENV.delete(key) }
      ENV.update(original)
    end

    it "posts the message to Twilio's API" do
      stub = stub_request(:post, url)
        .with(basic_auth: %w[AC123 secret], body: { "To" => "+351912000001", "From" => "Barbershop", "Body" => "Hi" })
        .to_return(status: 201)

      expect(described_class.new.deliver(to: "+351912000001", body: "Hi")).to be true
      expect(stub).to have_been_requested
    end

    it "raises a delivery error when Twilio refuses the message" do
      stub_request(:post, url).to_return(status: 400, body: "invalid number")

      expect { described_class.new.deliver(to: "+351912000001", body: "Hi") }
        .to raise_error(Messaging::SmsProviders::DeliveryError, /400/)
    end
  end
end
