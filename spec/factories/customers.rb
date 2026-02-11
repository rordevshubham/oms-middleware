# frozen_string_literal: true

FactoryBot.define do
  factory :customer do
    email { 'example@example.com' }
    first_name { 'John' }
    last_name { 'Dow' }
  end
end
