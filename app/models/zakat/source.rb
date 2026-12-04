# The references behind each rule, shown next to the figures they explain and
# listed in docs/zakat.md. Titles are citations, so they are not translated.
module Zakat::Source
  Reference = Struct.new(:key, :title, :url, keyword_init: true)

  ALL = [
    Reference.new(key: "hawl_hadith", title: "Sunan Abi Dawud 1573 - twenty dinars, two hundred dirhams, and no zakat until a year passes", url: "https://sunnah.com/abudawud:1573"),
    Reference.new(key: "nisab_silver", title: "Sahih al-Bukhari 1447 - no zakat on less than five awaq of silver", url: "https://sunnah.com/bukhari:1447"),
    Reference.new(key: "nisab_gold", title: "Zakat Foundation of America - nisab weights: 20 dinars = 85 g gold, 200 dirhams = 595 g silver", url: "https://www.zakat.org/how-zakat-calculated-on-wealth"),
    Reference.new(key: "aaoifi_35", title: "AAOIFI Shari'ah Standard No. 35 (Zakah)", url: "https://aaoifi.com/ss-35-zakah/?lang=en"),
    Reference.new(key: "hawl_methods", title: "Zakat Foundation of America - what is nisab (Hanafi vs. Maliki, Shafi'i and Hanbali on dips below nisab)", url: "https://www.zakat.org/what-is-ni-ab-in-islam"),
    Reference.new(key: "nzf_fluctuations", title: "National Zakat Foundation - fluctuations in net wealth during the year", url: "https://nzf.org.uk/knowledge/are-the-fluctuations-in-net-wealth-throughout-the-year-taken-into-consideration-for-zakat-payment/"),
    Reference.new(key: "solar_rate", title: "AAOIFI 2.5775% rate for a Gregorian zakat year (as applied by Amal Invest's calculator)", url: "https://amalinvest.com/zakat-calculator"),
    Reference.new(key: "nzf_shares", title: "National Zakat Foundation - shares, unit trusts and equity investments (25% proxy)", url: "https://nzf.org.uk/knowledge/shares-unit-trusts-and-equity-investments/"),
    Reference.new(key: "amja_retirement", title: "AMJA - zakat on retirement funds: withdrawable amount minus penalty and tax", url: "https://www.amjaonline.org/fatwa/en/82414/retirement-funds-and-zakat"),
    Reference.new(key: "nzf_crypto", title: "National Zakat Foundation - cryptocurrency is zakatable at market value", url: "https://nzf.org.uk/?p=7755"),
    Reference.new(key: "nzf_jewellery", title: "National Zakat Foundation - gold and silver kept as investment are always zakatable", url: "https://nzf.org.uk/knowledge/zakat-on-diamonds/"),
    Reference.new(key: "islamqa_personal_use", title: "IslamQA 224770 - no zakat on houses and cars kept for personal use", url: "https://islamqa.info/en/answers/224770"),
    Reference.new(key: "trade_goods", title: "Darul Ifta Birmingham - zakat on goods bought for resale at market value", url: "https://islamqa.org/hanafi/daruliftaa-birmingham/77184/zakat-on-goods-and-merchandise-2/"),
    Reference.new(key: "nzf_debts", title: "National Zakat Foundation - deductible liabilities", url: "https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/"),
    Reference.new(key: "seekers_long_term_debt", title: "SeekersGuidance - calculating zakat with long-term debts", url: "https://seekersguidance.org/answers/hanafi-fiqh/calculating-zakat-with-long-term-debts/"),
    Reference.new(key: "zakat_org_mortgage", title: "Zakat Foundation of America - can home mortgages be deducted?", url: "https://www.zakat.org/can-home-mortgages-be-deducted-from-zakat-as-debt")
  ].index_by(&:key).freeze

  def self.find(key)
    ALL.fetch(key)
  end

  def self.for(keys)
    keys.map { |key| find(key) }
  end
end
