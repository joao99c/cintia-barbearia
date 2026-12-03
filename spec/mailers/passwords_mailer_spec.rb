require "rails_helper"

RSpec.describe PasswordsMailer do
  let(:user) { users(:rui) }

  it "sends a link to reset the password" do
    mail = described_class.reset(user)

    expect(mail.to).to eq [ user.email_address ]
    expect(mail.subject).to eq I18n.t("passwords_mailer.reset.subject")
    expect(mail.body.encoded).to match(%r{/password/[^/"]+/edit})
  end

  it "invites a new member to set their password" do
    mail = described_class.invite(user)

    expect(mail.subject).to eq I18n.t("passwords_mailer.invite.subject", business: businesses(:shop).name)
    expect(mail.body.encoded).to match(%r{/password/[^/"]+/edit})
  end
end
