# Chaves de cache das secções do website que dependem da base de dados.
# Cada chave muda quando os dados mudam (updated_at mais recente + número de
# registos, para apanhar também o que foi apagado) e quando o design ou os
# textos do site mudam (TEMPLATE_DIGEST), por isso nunca é preciso limpar a cache.
module WebsiteHelper
  TEMPLATE_DIGEST = Digest::MD5.hexdigest(
    Dir[Rails.root.join("app/components/website/**/*"), Rails.root.join("config/locales/*.yml")].sort.map { |file| File.read(file) }.join
  )

  def website_cache_key(section)
    base = [ "website", section, TEMPLATE_DIGEST, I18n.locale, business.cache_key_with_version ]
    case section
    when :services then base + [ table_version(Service), table_version(ServiceCategory) ]
    when :team then base + [ table_version(User) ]
    when :hours then base + [ table_version(WorkingHour), table_version(User), business.today ]
    else raise ArgumentError, "secção desconhecida: #{section}"
    end
  end

  private

  # [updated_at mais recente, número de registos] numa só query, uma vez por pedido.
  def table_version(model)
    (@website_table_versions ||= {})[model] ||=
      model.pick(Arel.sql("MAX(updated_at)"), Arel.sql("COUNT(*)"))&.then { |max, count| "#{max&.utc&.to_fs(:usec)}-#{count}" }
  end
end
