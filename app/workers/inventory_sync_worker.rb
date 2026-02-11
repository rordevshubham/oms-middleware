# frozen_string_literal: true

class InventorySyncWorker
  include Sidekiq::Worker
  CC_VC = :cc_vc
  HD_VC = :hd_vc
  VC_LOCATION_TYPES = {
    CC_VC => 'cc',
    HD_VC => 'hd'
  }.freeze
  GIFT_WRAP_SKUS = %w[472166].freeze
  ACTIVE_STATUS = 'active'

  attr_accessor :country_code, :vc_key, :retailer

  sidekiq_options queue: :priority, retry: 2

  def perform(country_code, vc_key)
    @country_code = country_code.to_s
    @vc_key = vc_key.to_sym

    @retailer = FluentOmsSdk::Retailer.by_country_code(country_code)
    return unless retailer.vc_available? vc_key

    execute
  end

  private

  def execute
    new_time
    results = []
    options = {
      catalogue_ref: retailer.vcs[vc_key],
      updated_on: { from: updated_on_from },
      status: ACTIVE_STATUS,
      first: 1000
    }

    Oms.get_virtual_position(retailer, options) do |node|
      next if GIFT_WRAP_SKUS.include?(node.product_ref)

      results << vp_to_inv(node)
    end

    Publishers::InventoryPositions.new(results).publish

    create_timestamp(timestamp)
  end

  def create_timestamp(time_obj)
    Rails.cache.write(redis_key, format_time(time_obj))
  end

  def last_timestamp
    Rails.cache.read(redis_key)
  end

  def vp_to_inv(position)
    {
      sku: position.product_ref,
      country: country_code,
      on_hand: position.quantity,
      plant: position.group_ref,
      type: VC_LOCATION_TYPES[vc_key],
      source: 'FM InventorySyncWorker',
      timestamp: Time.parse(position.updated_on).to_i
    }
  end

  def new_time
    @new_time ||= Time.current
  end

  def timestamp
    new_time - buffer
  end

  def updated_on_from
    create_timestamp((interval + buffer).ago) if last_timestamp.blank?

    last_timestamp
  end

  def format_time(time_obj)
    time_obj.utc.iso8601(3)
  end

  def redis_key
    "inventory/sync/#{vc_key.downcase}/#{country_code}"
  end

  def interval
    30 * 60.seconds
  end

  def buffer
    15.seconds
  end
end
