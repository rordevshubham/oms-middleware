# frozen_string_literal: true

FactoryBot.define do
  factory :waybill do
    ec_waybill_id { 1 }
    order
  end
end
