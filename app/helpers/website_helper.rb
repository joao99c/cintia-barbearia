# Cache keys for the website sections that depend on the database.
# Each key changes when the data changes (latest updated_at + record count,
# to also catch deletions) and when the site's design or texts change
# (TEMPLATE_DIGEST), so the cache never needs clearing.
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
    else raise ArgumentError, "unknown section: #{section}"
    end
  end

  private

  # [latest updated_at, record count] in a single query, once per request.
  def table_version(model)
    (@website_table_versions ||= {})[model] ||=
      model.pick(Arel.sql("MAX(updated_at)"), Arel.sql("COUNT(*)"))&.then { |max, count| "#{max&.utc&.to_fs(:usec)}-#{count}" }
  end
end
