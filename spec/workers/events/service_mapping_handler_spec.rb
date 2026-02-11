# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Events::ServiceMappingHandler do
  let(:subject) { described_class.new }
  let(:event) { { 'event_type' => event_type } }
  let(:job_setter) { double }

  describe '#perform' do
    context 'fraud hold approve event' do
      let(:event_type) { 'Events::FraudHoldApprove' }

      it 'updates ecomm to processing' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'collection reminder event' do
      let(:event_type) { 'Events::CollectionReminder' }

      it 'triggers collection reminder notification' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::CollectionReminder', event)

        subject.perform(event)
      end
    end

    context 'collection otp event' do
      let(:event_type) { 'Events::CollectionOtp' }

      it 'triggers order collection otp' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'critical').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::SendCollectionOtpService', event)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::SendCollectionOtp', event)

        subject.perform(event)
      end
    end

    context 'fulfilment eta event' do
      let(:event_type) { 'Events::FulfilmentEta' }

      it 'triggers ecomm order collection_eta and last mile cc_order_eta  ' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::FulfilmentEtaUpdateService', event)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::FulfilmentEta', event)

        subject.perform(event)
      end
    end

    context 'order in transit event' do
      let(:event_type) { 'Events::OrderInTransit' }

      it 'triggers last mile order-in-transit email and updates ecomm order line items fullfilled_quantity update and status' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)
        expect(job_setter).to receive(:perform_async).with('Orders::LineItemsUpdateService', event)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::InTransit', event)

        subject.perform(event)
      end
    end

    context 'fulfilment expired event' do
      let(:event_type) { 'Events::FulfilmentExpired' }

      it 'triggers last mile cancellation email and updates ecomm order to cancelled' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::Cancelled', event)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'order pending wave event' do
      let(:event_type) { 'Events::OrderPendingWave' }

      it 'triggers last mile store notification email' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'default').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::StoreNotification', event)

        subject.perform(event)
      end
    end

    context 'order cancelled  event' do
      let(:event_type) { 'Events::OrderCancelled' }

      it 'triggers last mile cancellation email' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::Cancelled', event)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'processing event' do
      let(:event_type) { 'Events::Processing' }

      it 'updates ecomm order to processing' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'received event' do
      let(:event_type) { 'Events::Received' }

      it 'updates ecomm order to receive' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'remorse hold event' do
      let(:event_type) { 'Events::RemorseHold' }

      it 'updates ecomm order to remorse hold' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'awaiting collection event' do
      let(:event_type) { 'Events::AwaitingCollection' }

      it 'triggers last mile ready-for-pick-up and updates ecomm order status' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)

        expect(job_setter).to receive(:perform_async).with('Orders::LineItemsUpdateService', event)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::ReadyForPickUp', event)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)
        subject.perform(event)
      end
    end

    context 'order collected by customer event' do
      let(:event_type) { 'Events::OrderCollectedByCustomer' }

      it 'triggers last mile notification and updates ecomm order status' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'default').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::CollectedByCustomer', event)

        subject.perform(event)
      end
    end

    context 'order lost in transit event' do
      let(:event_type) { 'Events::OrderLostInTransit' }

      it 'triggers last mile order-lost-in-transit email and updates ecomm order status' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)
        expect(job_setter).to receive(:perform_async).with('Tms::LastMileNotification::LostInTransit', event)

        subject.perform(event)
      end
    end

    context 'order damaged event' do
      let(:event_type) { 'Events::OrderDamaged' }

      it 'updates ecomm order status' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end

    context 'order returned to sender event' do
      let(:event_type) { 'Events::ReturnedToSender' }

      it 'updates ecomm order status' do
        allow(Events::SchedulerWorker).to receive(:set).with(queue: 'priority').and_return(job_setter)
        expect(job_setter).to receive(:perform_async).with('Orders::OrderStatusUpdateService', event)

        subject.perform(event)
      end
    end
  end
end
