module Admin
  class ClientsController < BaseController
    def index
      @query = params[:q]
      @clients = Client.search(@query).order(updated_at: :desc).limit(100)
    end

    def show
      @client = Client.find(params[:id])
      @bookings = @client.bookings.includes(:service, :user).order(starts_at: :desc).limit(50)
    end

    # Notas internas e bloqueio (impede novas marcações online deste número).
    def update
      @client = Client.find(params[:id])
      case params[:block]
      when "1" then @client.block!
      when "0" then @client.unblock!
      end
      @client.update!(notes: params.dig(:client, :notes)) if params.dig(:client, :notes)
      redirect_to admin_client_path(@client), notice: "Cliente atualizado."
    end
  end
end
