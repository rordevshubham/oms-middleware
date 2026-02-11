# frozen_string_literal: true

require 'rails_helper'

RSpec.describe WebhookAuthenticator do
  let(:sdk_authenticator) { double.as_null_object }

  before do
    allow(described_class).to receive(:public_key).and_return('')
    allow(described_class).to receive(:authenticator).and_return(sdk_authenticator)
  end

  shared_examples 'verify signature with fluent sdk' do
    let(:result) { described_class.verify(request_headers, payload) }
    let(:sdk_response) {}

    before do
      allow(sdk_authenticator).to receive(auth_method).and_return(sdk_response)
    end

    context 'verification success' do
      let(:sdk_response) { true }

      it 'should return true' do
        expect(result).to be true
      end
    end

    context 'verification failure' do
      let(:sdk_response) { false }

      it 'should return false' do
        expect(result).to be false
      end
    end
  end

  describe '#verify' do
    let(:payload) { 'request_body' }
    let(:signature) { 'signed_request_body' }
    let(:encoded_signature) { Base64.encode64 signature }

    context 'with both headers present' do
      let(:request_headers) do
        { 'flex.signature' => encoded_signature, 'fluent-signature' => encoded_signature }
      end
      let(:auth_method) { :verify_sha512 }

      it 'should delegate #verify_sha512 to sdk' do
        expect(sdk_authenticator).to receive(auth_method).with(signature, 'request_body')
        described_class.verify(request_headers, payload)
      end

      include_examples 'verify signature with fluent sdk'
    end

    context "with 'fluent-signature' HTTP request header" do
      let(:request_headers) { { 'fluent-signature' => encoded_signature } }
      let(:auth_method) { :verify_sha512 }

      it 'should delegate #verify_sha512 to sdk' do
        expect(sdk_authenticator).to receive(auth_method).with(signature, 'request_body')
        described_class.verify(request_headers, payload)
      end

      include_examples 'verify signature with fluent sdk'
    end

    context "with 'flex.signature' HTTP request header" do
      let(:request_headers) { { 'flex.signature' => encoded_signature } }
      let(:auth_method) { :verify_md5 }

      it 'should delegate #verify_md5 to sdk' do
        expect(sdk_authenticator).to receive(auth_method).with(signature, 'request_body')
        described_class.verify(request_headers, payload)
      end

      include_examples 'verify signature with fluent sdk'
    end

    context 'no auth headers present' do
      let(:request_headers) { {} }
      let(:res) { described_class.verify(request_headers, payload) }

      it 'should return false' do
        expect(res).to be false
      end
    end
  end
end
