# Base dos comandos de domínio (padrão Command, GoF): cada caso de uso é um objeto
# com uma única responsabilidade e um único ponto de entrada, .call.
class ApplicationCommand
  def self.call(...) = new(...).call

  private

  def success(value = nil) = Result.success(value)

  def failure(error, value = nil) = Result.failure(error, value)
end
