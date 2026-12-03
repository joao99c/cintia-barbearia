require "rails_helper"

RSpec.describe "Password reset" do
  let(:user) { users(:rui) }
  let(:token) { user.generate_token_for(:password_reset) }

  it "emails a reset link to an active member" do
    get new_password_path
    expect(response).to have_http_status(:ok)

    expect { post passwords_path, params: { email_address: " RUI@example.com " } }
      .to have_enqueued_mail(PasswordsMailer, :reset)
    expect(response).to redirect_to(new_session_path)
  end

  it "gives the same answer for an unknown email, without sending anything" do
    expect { post passwords_path, params: { email_address: "nobody@example.com" } }.not_to have_enqueued_mail
    expect(flash[:notice]).to eq I18n.t("passwords.create.sent")
  end

  it "sets a new password and signs out the member's sessions" do
    user.sessions.create!

    get edit_password_path(token)
    expect(response).to have_http_status(:ok)

    patch password_path(token), params: { password: "new-password-1", password_confirmation: "new-password-1" }

    expect(response).to redirect_to(new_session_path)
    expect(user.reload.authenticate("new-password-1")).to be_truthy
    expect(user.sessions).to be_empty
  end

  it "refuses passwords that don't match" do
    patch password_path(token), params: { password: "new-password-1", password_confirmation: "other" }

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "refuses an invalid link" do
    get edit_password_path("not-a-token")

    expect(response).to redirect_to(new_password_path)
    expect(flash[:alert]).to eq I18n.t("passwords.expired")
  end
end
