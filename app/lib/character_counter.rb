# frozen_string_literal: true

class CharacterCounter
  URL_RE = %r{https?://[^\s]+}

  def self.count(text)
    text.to_s
        .unicode_normalize(:nfc)
        .gsub(URL_RE, ' ')
        .gsub(Account::MENTION_RE, ' ')
        .gsub(CustomEmoji::SCAN_RE, ' ')
        .scan(/[\p{L}\p{N}]/)
        .size
  end

  def self.total_for(account)
    Rails.cache.fetch("character_count:#{account.id}", expires_in: 10.minutes) do
      total = 0

      Status.unscoped
            .where(account_id: account.id, reblog_of_id: nil, deleted_at: nil)
            .select(:id, :text, :spoiler_text)
            .find_each do |status|
              total += count(status.spoiler_text) + count(status.text)
            end

      total
    end
  end
end
