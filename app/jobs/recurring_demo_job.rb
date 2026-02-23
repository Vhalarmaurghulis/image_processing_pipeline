class RecurringDemoJob < ApplicationJob
    queue_as :default
  
    def perform
      Rails.logger.info "[RecurringDemoJob] I ran at #{Time.current}"
    end
  end