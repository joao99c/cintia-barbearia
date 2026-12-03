# File names with acronyms.
Rails.autoloaders.each do |autoloader|
  autoloader.inflector.inflect("google_oauth" => "GoogleOAuth")
end
