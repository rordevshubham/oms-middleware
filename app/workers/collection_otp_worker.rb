# frozen_string_literal: true

class CollectionOtpWorker
  include Sidekiq::Worker

  SUCCESS     = '0'
  THROTTLED   = '1'
  RETRY_DELAY = 10 # seconds
  private_constant :SUCCESS, :THROTTLED, :RETRY_DELAY

  sidekiq_options queue: :priority, retry: 2

  sidekiq_retry_in do |_count, exception|
    case exception
    when Errors::OtpRequestThrottledError, Timeout::Error
      RETRY_DELAY
    else
      :kill
    end
  end

  def perform(args)
    set_instance_variables(args.with_indifferent_access)
    return notify_bugsnag("fulfilment is in #{@status} status") unless @status == 'AWAITING_COLLECTION'
    return notify_bugsnag("invalid phone number #{@phone_number}") unless @valid_number

    handle_response(send_otp)
  end

  private

  def set_instance_variables(args)
    @order_ref = args[:order_ref]
    @status = args[:fulfilment_status]
    @phone_number = args[:phone_number]
    @valid_number = args[:valid_number]
    @otp = args[:otp]
    @order_number = args[:order_number]
    @country_code = args[:country_code]
  end

  def send_otp
    VonageSmsService::OtpService.new(@phone_number, @otp, @order_number, @country_code).call
  end

  def handle_response(resp)
    message = resp.entity.attributes[:messages].first
    status = message.attributes[:status]

    Message.create!(
      uuid: message.attributes[:message_id],
      order_number: @order_number,
      status: status
    )

    raise Errors::OtpRequestThrottledError if status == THROTTLED
    return notify_bugsnag("received non-zero status #{status}") if status != SUCCESS

    Rails.logger.info("Order #{@order_ref} Collection OTP sent successfully")
  end

  def notify_bugsnag(reason)
    Bugsnag.notify("Order #{@order_ref} Collection OTP not sent: #{reason}")
  end
end
