# frozen_string_literal: true

FactoryBot.define do
  factory :order do
    email { 'johndoe@example.com' }
    total_pre_gst { 123.025 }
    gst { 12.3025 }
    gst_percent { 10 }
    ec_order_id { 11_233_234 }
    state { 'paid' }
    order_number { 'LX_11233234' }
    delivery_date { 4.days.after }
    picking_date { 1.day.after }
    payment_type { 'KLARNA' }
    discount { 200 }
    notes { '' }
    shipping_cost { 123 }
    currency { 'AUD' }
    send_as_gift { true }
    delivery_window_tier { 'standard' } # new field
    shipping_provider_name { 'aupost' } # new field
    confirmed_at { 2.minutes.ago }
    language { 'en' }
    ec_updated_at { 2.minutes.ago }
    discount_coupon_code { 'dc123123' }
    gift_card_number { 'gf12345' }
    gift_card_amount { 1231 }
    estimated_delivery_days { 3 }
    customer do
      {
        first_name: 'John',
        last_name: 'Doe',
        loyalty_id: '1234567890123',
        card_number: '1234567890123',
        customer_id: '1312332',
        mobile_phone: '123456789',
        loyalty_status: 'black'
      }
    end
    address do
      {
        first_name: 'John',
        last_name: 'Doe',
        mobile_phone: '9xxxxxxxx',
        email: 'example@example.com',
        address_1: 'Address DR',
        address_2: '',
        address_3: nil,
        shipping_instruction: nil,
        shipping_provider_id: 1,
        city: 'CITY',
        address_state: 'NSW',
        country_iso_alpha_2: 'AU',
        area_code: nil,
        postal_code: 'postal_code',
        user_full_name: 'John Doe',
        home_phone: '53xxxxxxx',
        address_details: {}
      }
    end

    factory :order_with_line_items do
      transient do
        line_item_count { 2 }
      end

      line_items do
        Array.new(line_item_count) { association(:line_item) }
      end
    end
  end
end
