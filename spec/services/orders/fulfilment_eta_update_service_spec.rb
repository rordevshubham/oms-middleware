# frozen_string_literal: true

require 'rails_helper'

describe Orders::FulfilmentEtaUpdateService do
  let(:subject) { described_class.new }
  let(:fulfilment) do
    {
      toAddress: {
        country: 'AU'
      }
    }
  end
  let(:entities) { { fulfilment:, order: { countryCode: 'AU' } } }
  let(:event) { double(Events::FulfilmentEta, data: { entities: }) }

  describe '#call' do
    let(:publisher) { double('publisher') }

    it 'calls publisher' do
      expect(Publishers::FulfilmentEta).to receive(:new).with(entities).and_return(publisher)
      expect(publisher).to receive(:publish)
      subject.call(event)
    end
  end
end
