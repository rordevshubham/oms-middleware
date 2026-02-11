# frozen_string_literal: true

FactoryBot.define do
  factory :line_item do
    product_ref { '234328' }
    variant_id { '2738473' }
    is_virtual_bundle { false }
    is_sample { false }
    ec_line_item_id { 12_314_123 }
    price { 40 }
    sale_discount { 32 }
    quantity { 3 }
    discount { 20 }
    gst { 23 }
    promotional_relationship { [12_314_124] }
    ec_updated_at { 10.minutes.ago }
    is_gift_box { false }
    gift_box { {} }
    brand_name { 'Gucci' }
    product_description { 'perfume 60ml' }
    order
  end
end
