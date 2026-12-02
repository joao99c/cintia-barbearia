# Contexto do pedido (ou do job) atual. O Rails limpa-o no fim de cada um.
class Current < ActiveSupport::CurrentAttributes
  attribute :session
  attribute :business # memória de Business.current
  delegate :user, to: :session, allow_nil: true
end
