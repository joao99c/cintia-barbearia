# Resultado de um comando: sucesso com um valor, ou falha com uma mensagem.
Result = Data.define(:ok, :value, :error) do
  def self.success(value = nil) = new(ok: true, value: value, error: nil)

  def self.failure(error, value = nil) = new(ok: false, value: value, error: error)

  def success? = ok

  def failure? = !ok
end
