# Context for the current request (or job). Rails resets it after each one.
class Current < ActiveSupport::CurrentAttributes
  attribute :session
  attribute :business # memoizes Business.current
  delegate :user, to: :session, allow_nil: true
end
