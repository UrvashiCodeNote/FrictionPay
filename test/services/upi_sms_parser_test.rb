require "test_helper"

class UpiSmsParserTest < ActiveSupport::TestCase
  test "parses amount merchant and source app from upi message" do
    parsed = UpiSmsParser.new(
      message_text: "INR 500 paid to chai@okaxis via PhonePe Ref no 12345"
    ).parse!

    assert_equal 500, parsed[:amount].to_i
    assert_equal "chai@okaxis", parsed[:merchant]
    assert_equal "PhonePe", parsed[:source_app]
  end

  test "uses preferred source app when provided" do
    parsed = UpiSmsParser.new(
      message_text: "Rs 300 paid to Ramesh Kirana on 27-02-2026",
      preferred_source_app: "Paytm"
    ).parse!

    assert_equal 300, parsed[:amount].to_i
    assert_equal "Ramesh Kirana", parsed[:merchant]
    assert_equal "Paytm", parsed[:source_app]
  end

  test "raises parse error for blank input" do
    assert_raises(UpiSmsParser::ParseError) do
      UpiSmsParser.new(message_text: "").parse!
    end
  end
end
