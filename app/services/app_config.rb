module AppConfig
  module_function

  def google_client_id
    credential(:google, :client_id) || ENV["GOOGLE_CLIENT_ID"]
  end

  def google_client_secret
    credential(:google, :client_secret) || ENV["GOOGLE_CLIENT_SECRET"]
  end

  def authorized_email
    credential(:authorized_email) || ENV["AUTHORIZED_EMAIL"]
  end

  def ynab_access_token
    credential(:ynab, :access_token) || ENV["YNAB_ACCESS_TOKEN"] || raise("Missing YNAB access token")
  end

  # The default plan (YNAB's API calls plans "budgets").
  def ynab_budget_id
    credential(:ynab, :budget_id) || ENV["YNAB_BUDGET_ID"] || raise("Missing YNAB budget ID")
  end

  # Every plan offered when linking a receipt, default first.
  def ynab_budget_ids
    extra = credential(:ynab, :additional_budget_ids) || ENV["YNAB_ADDITIONAL_BUDGET_IDS"].to_s.split(",")
    [ynab_budget_id, *extra].map { |id| id.to_s.strip }.reject(&:empty?).uniq
  end

  def app_host
    credential(:app_host) || ENV["APP_HOST"]
  end

  def credential(*keys)
    keys.reduce(Rails.application.credentials) do |cred, key|
      cred&.respond_to?(key) ? cred.send(key) : nil
    end
  end
end
