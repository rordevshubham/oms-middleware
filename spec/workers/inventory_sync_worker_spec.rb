# frozen_string_literal: true

require 'rails_helper'

describe InventorySyncWorker do
  let(:country_code) { 'sg' }
  let(:vc_key) { InventorySyncWorker::CC_VC }
  let(:retailer) { double(FluentOmsSdk::Retailer, vcs: { vc_key => 'catalogue_ref' }) }
  let(:redis_key) { "inventory/sync/#{vc_key.downcase}/#{country_code}" }

  before do
    allow(FluentOmsSdk::Retailer).to receive(:by_country_code).with(country_code).and_return(retailer)
    allow(retailer).to receive(:vc_available?).with(vc_key).and_return(true)
    allow(Time.zone).to receive(:now).and_return(Time.parse('2024-02-10 12:00:00 UTC'))
    allow(Rails.cache).to receive(:write)
    allow(Rails.cache).to receive(:read).with(redis_key).and_return(nil)
    allow(Oms).to receive(:get_virtual_position).and_yield(double(product_ref: '123', quantity: 10, group_ref: 'WH01',
                                                                  updated_on: Time.zone.now.to_s))
    allow(Publishers::InventoryPositions).to receive(:new).and_return(double(Publishers::InventoryPositions,
                                                                             publish: true))
  end

  describe '#perform' do
    context 'when retailer VC is available' do
      it 'calls execute method' do
        worker = described_class.new
        expect(worker).to receive(:execute)
        worker.perform(country_code, vc_key)
      end
    end

    context 'when retailer VC is not available' do
      before do
        allow(retailer).to receive(:vc_available?).with(vc_key).and_return(false)
      end

      it 'does not call execute method' do
        worker = described_class.new
        expect(worker).not_to receive(:execute)
        worker.perform(country_code, vc_key)
      end
    end
  end

  describe '#execute' do
    it 'fetches inventory data and publishes it' do
      worker = described_class.new
      worker.perform(country_code, vc_key)

      expect(Oms).to have_received(:get_virtual_position).with(retailer,
                                                               hash_including(:catalogue_ref, :updated_on, :first))
      expect(Publishers::InventoryPositions).to have_received(:new)
    end
  end
end
