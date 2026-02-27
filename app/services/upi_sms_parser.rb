class UpiSmsParser
  class ParseError < StandardError; end

  SUPPORTED_APPS = ExpenseTransaction::UPI_APPS.freeze

  def initialize(message_text:, preferred_source_app: nil)
    @message_text = message_text.to_s.squish
    @preferred_source_app = preferred_source_app.to_s
  end

  def parse!
    raise ParseError, "Paste a valid UPI payment message." if message_text.blank?

    amount = parse_amount
    merchant = parse_merchant
    source_app = parse_source_app

    {
      amount: amount,
      merchant: merchant,
      source_app: source_app
    }
  end

  private

  attr_reader :message_text, :preferred_source_app

  def parse_amount
    match = message_text.match(/(?:rs\.?|inr|₹)\s*([0-9]+(?:[.,][0-9]{1,2})?)/i)
    raise ParseError, "Could not detect transaction amount from message." unless match

    BigDecimal(match[1].tr(",", "."))
  end

  def parse_merchant
    upi_match = message_text.match(/\b([a-z0-9.\-_]{2,}@[a-z]{2,})\b/i)
    return upi_match[1] if upi_match

    merchant_match = message_text.match(/(?:to|at|paid to)\s+([a-z0-9 .,'&()\-]{3,80})/i)
    raise ParseError, "Could not detect payee from message." unless merchant_match

    merchant_match[1].strip.gsub(/\s+on\s+\d{1,2}[-\/]\d{1,2}[-\/]\d{2,4}.*/i, "")
  end

  def parse_source_app
    preferred = preferred_source_app.strip
    return preferred if SUPPORTED_APPS.include?(preferred)

    normalized = message_text.downcase
    return "GPay" if normalized.include?("gpay") || normalized.include?("google pay")
    return "PhonePe" if normalized.include?("phonepe")
    return "Paytm" if normalized.include?("paytm")

    "GPay"
  end
end
