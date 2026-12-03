# Nenhum pedido HTTP sai dos testes. O localhost fica livre para o Capybara e o Chrome.
require "webmock/rspec"

WebMock.disable_net_connect!(allow_localhost: true)
