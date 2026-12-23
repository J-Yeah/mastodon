# frozen_string_literal: true

class Api::V1::CharacterCountsController < Api::BaseController
  before_action -> { doorkeeper_authorize! :read, :'read:statuses' }
  before_action :require_user!
  before_action :require_counter_bot!

  def index
    render json: mutual_accounts.map { |account|
      {
        id: account.id.to_s,
        username: account.username,
        character_count: CharacterCounter.total_for(account),
      }
    }
  end

  private

  def require_counter_bot!
    bot_username = ENV.fetch('CHARACTER_COUNT_BOT', nil)

    forbidden unless bot_username.present? && current_account.username.casecmp?(bot_username)
  end

  def mutual_accounts
    accounts = Account.local
                      .without_suspended
                      .where(id: current_account.active_relationships.select(:target_account_id))
                      .where(id: current_account.passive_relationships.select(:account_id))

    accounts = accounts.with_username(params[:username]) if params[:username].present?
    accounts
  end
end
