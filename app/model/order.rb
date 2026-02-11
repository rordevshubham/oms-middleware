# frozen_string_literal: true

class Order < ApplicationRecord
  TEST_COUPON_CODES = ['THISISATESTORDER'].freeze
  FRAUD_CHECK_PENDING_STATE = 'fraud_check_pending'
  has_many :line_items, dependent: :destroy
  has_one :waybill, -> { order('waybills.created_at DESC') }, dependent: :destroy

  self.ignored_columns = %w[title country_code]

  def test_order?
    TEST_COUPON_CODES.include? discount_coupon_code
  end

  def pending_fraud_check?
    state == FRAUD_CHECK_PENDING_STATE
  end

  # total_pre_gst is total without shipping cost or gst, but it's after all discount and markdown
  def total
    total_pre_gst + shipping_cost + gst
  end

  def total_without_gift_card
    total - gift_card_amount
  end

  def partially_paid_with_gift_card?
    gift_card_amount != 0 && payment_type != 'GIFTCARD'
  end

  def fully_paid_with_gift_card?
    gift_card_amount != 0 && payment_type == 'GIFTCARD'
  end

  def relay_number
    self_collect? ? self_collect_details['station_id'] : ''
  end

  def self_collect?
    self_collect_provider.present?
  end

  def self_collect_provider
    self_collect_details['provider']
  end

  def shipping_tax
    gst_percent / (100.0 + gst_percent) * shipping_cost
  end

  def full_address
    "#{address['address_1']} #{address['address_2']} #{address['address_3']}"
  end

  def customer_full_name
    "#{address['first_name']} #{address['last_name']}"
  end

  def shipping_address_1
    self_collect? ? self_collect_address_1 : address['address_1']
  end

  def shipping_address_2
    self_collect? ? self_collect_address_2 : address['address_2']
  end

  def self_collect_address_1
    case self_collect_provider
    when 'au_post'
      au_post_address_1
    when 'singpost'
      singpost_address_1
    else
      Bugsnag.notify("Unknown self collect provider #{self_collect_provider} for Order #{ec_order_id}")
    end
  end

  def self_collect_address_2
    case self_collect_provider
    when 'au_post'
      au_post_address_2
    when 'singpost'
      singpost_address_2
    else
      Bugsnag.notify("Unknown self collect provider #{self_collect_provider} for Order #{ec_order_id}")
    end
  end

  def au_post_address_1
    self_collect_details['address_type']
  end

  def au_post_address_2
    address['address_1']
  end

  def singpost_address_1
    address1 = "#{self_collect_details['house_block_number']} #{self_collect_details['building_name']}"
    if self_collect_details['storey'].present? && self_collect_details['unit_number'].present?
      address1 = "##{self_collect_details['storey']}-#{self_collect_details['unit_number']}, #{address1}"
    end
    address1
  end

  def singpost_address_2
    self_collect_details['street_name']
  end

  def shipping_postal_code
    if self_collect? && self_collect_provider == 'singpost'
      self_collect_details['sort_code']
    else
      address['postal_code']
    end
  end

  def customer_info
    {
      title: nil,
      first_name: customer['first_name'],
      last_name: customer['last_name'],
      email:,
      mobile_phone: customer['mobile_phone'],
      country_code:,
      card_number: customer['card_number'],
      loyalty_id: customer['loyalty_id'],
      ecomm_customer_id: customer['customer_id'],
      language:,
      loyalty_tier: customer['loyalty_status']
    }
  end

  def discountable_line_items
    line_items.where.not(discount: 0)
  end

  def country_code
    address['country_iso_alpha_2']
  end

  def self_collect_details
    address['address_details'] || {}
  end

  # when order discount is distributed to lines, and then rounded to cents, their sum
  # might not equal to original discount anymore due to loss of decimal points
  # we'll also use add the discrepancy to this line when we create the order payload to OMS
  def adjustment_line_item
    discountable_line_items.order(ec_line_item_id: :desc).last
  end
end
