# Nomes de ficheiros com siglas.
Rails.autoloaders.each do |autoloader|
  autoloader.inflector.inflect("google_oauth" => "GoogleOAuth")
end
