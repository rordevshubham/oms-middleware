# frozen_string_literal: true

require 'rails_helper'

RSpec.describe VonageSmsService::OtpService do
  let(:phone_number) { '+6585559583' }
  let(:otp) { '4590' }
  let(:order_number) { 'LX-1234567898765' }
  let(:country_code) { 'sg' }
  let(:client) { double }
  let(:sms) { double }

  subject { described_class.new(phone_number, otp, order_number, country_code) }

  describe '#call' do
    context 'for country SG' do
      it 'sends sms using Vonage SMS service client with sender as Test' do
        allow(client).to receive(:sms).and_return(sms)
        allow(sms).to receive(:send).and_return(:response)
        expect(subject.send(:sender)).to eq('Test')
        expect(VonageSmsService::Client).to receive(:client).and_return(client)
        expect(subject.call).to eq(:response)
      end
    end

    context 'for country MY' do
      let(:country_code) { 'my' }

      it 'sends sms using Vonage SMS service client with 61758 as sender' do
        allow(client).to receive(:sms).and_return(sms)
        allow(sms).to receive(:send).and_return(:response)
        expect(subject.send(:sender)).to eq(61_758)
        expect(VonageSmsService::Client).to receive(:client).and_return(client)
        expect(subject.call).to eq(:response)
      end
    end
  end
end
