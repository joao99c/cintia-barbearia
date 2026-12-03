# Base for domain commands (Command pattern, GoF): each use case is an object
# with a single responsibility and a single entry point, .call.
class ApplicationCommand
  def self.call(...) = new(...).call

  private

  def success(value = nil) = Result.success(value)

  def failure(error, value = nil) = Result.failure(error, value)
end
