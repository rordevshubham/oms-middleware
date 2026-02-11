# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SapStateMapper do
  let(:subject) { described_class.new(:au) }

  before do
    mapping = {
      au: {
        'south australia' => 'SA'
      }
    }

    stub_const('SapStateMapper::MAPPINGS', mapping)
  end

  describe '#sap_state' do
    context 'has mapping' do
      it 'maps input state to correct sap state' do
        expect(subject.sap_state('South Australia')).to eq('SA')
      end
    end

    context 'no mapping' do
      it 'returns input state' do
        expect(subject.sap_state('NSW')).to eq('NSW')
      end
    end
  end
end
