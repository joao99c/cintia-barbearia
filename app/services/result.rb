# A command's result: success with a value, or failure with a message.
Result = Data.define(:ok, :value, :error) do
  def self.success(value = nil) = new(ok: true, value: value, error: nil)

  def self.failure(error, value = nil) = new(ok: false, value: value, error: error)

  def success? = ok

  def failure? = !ok
end
